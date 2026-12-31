#!/usr/bin/env bash
# setup-kali.sh - pc ke andar poora Kali Linux (alag rootfs), plus pc-kali wrapper.
# SIRF apne systems par kaam karo. Doosre ke network par scan karna illegal hai.
set -euo pipefail
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PC="${PC_BIN:-$HERE/pc}"
KALI="${PC_KALI_ROOTFS:-$HOME/.local/share/zama-pc/kali}"
MIRROR="${PC_KALI_MIRROR:-http://http.kali.org/kali}"
INSIDE="/mnt/host${KALI#$HOME}"

if [ -x "$KALI/bin/bash" ]; then
  echo "==> Kali pehle se maujood: $KALI"
else
  echo "==> Kali base debootstrap: $MIRROR"
  "$PC" "export DEBIAN_FRONTEND=noninteractive
apt-get update -qq
apt-get install -y -qq --no-install-recommends debootstrap gnupg ca-certificates >/dev/null
cd /tmp
KR=\$(curl -fsS '$MIRROR/pool/main/k/kali-archive-keyring/' | grep -o 'kali-archive-keyring_[^\"]*_all.deb' | sort -u | tail -1)
[ -n \"\$KR\" ] || { echo 'kali-archive-keyring nahi mila'; exit 1; }
curl -fsSLO '$MIRROR/pool/main/k/kali-archive-keyring/'\$KR
dpkg -i \$KR >/dev/null
mkdir -p '$INSIDE'
debootstrap --variant=minbase --include=ca-certificates,kali-archive-keyring \
  --keyring=/usr/share/keyrings/kali-archive-keyring.gpg \
  kali-rolling '$INSIDE' '$MIRROR'"
fi

echo "==> Kali ke andar apt theek karo"
cat > "$KALI/etc/apt/apt.conf.d/99-zama-pc" <<'CONF'
APT::Sandbox::User "root";
Acquire::Check-Valid-Until "false";
CONF
if [ -s /etc/resolv.conf ]; then cp /etc/resolv.conf "$KALI/etc/resolv.conf"; fi

echo "==> wrapper: $HOME/.local/bin/pc-kali"
mkdir -p "$HOME/.local/bin"
install -m 0755 "$HERE/pc-kali" "$HOME/.local/bin/pc-kali"

echo "==> Kali me tools"
"$HOME/.local/bin/pc-kali" 'export DEBIAN_FRONTEND=noninteractive
apt-get update -qq
apt-get install -y -qq --no-install-recommends \
  nmap netcat-openbsd tcpdump dnsutils whois traceroute \
  sqlmap nikto hydra john hashcat \
  aircrack-ng wireshark-common tshark \
  binwalk steghide gobuster whatweb \
  python3 python3-pip git curl wget jq ffmpeg >/dev/null || true
apt-get clean' || echo "NOTE: kuch packages chhoot gaye, upar dekho"

echo "==> test"
"$HOME/.local/bin/pc-kali" 'id -u; . /etc/os-release; echo "$PRETTY_NAME"; for t in nmap sqlmap nikto hydra john hashcat tshark gobuster binwalk; do printf "%-10s %s\n" "$t" "$(command -v $t >/dev/null && echo ok || echo -)"; done'
