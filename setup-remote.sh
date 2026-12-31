#!/usr/bin/env bash
# setup-remote.sh - phone se PC control: SSH + Telegram bot.
set -euo pipefail
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PC="${PC_BIN:-$HERE/pc}"
KEYDIR="${PC_SSH_DIR:-$HOME/.local/share/zama-pc/ssh}"
ROOTFS="${PC_ROOTFS:-$HOME/.local/share/zama-pc/rootfs}"

echo "==> andar sshd + python3"
"$PC" 'export DEBIAN_FRONTEND=noninteractive
apt-get update -qq
apt-get install -y -qq --no-install-recommends openssh-server python3 >/dev/null
mkdir -p /root/.ssh /run/sshd
chmod 700 /root/.ssh
sed -i "s/^#\?PermitRootLogin.*/PermitRootLogin prohibit-password/" /etc/ssh/sshd_config
sed -i "s/^#\?PasswordAuthentication.*/PasswordAuthentication no/" /etc/ssh/sshd_config
' || true

echo "==> key banao (ek dafa): $KEYDIR/id_ed25519"
mkdir -p "$KEYDIR"
if [ ! -f "$KEYDIR/id_ed25519" ]; then
  ssh-keygen -t ed25519 -N "" -f "$KEYDIR/id_ed25519" -C "zama-pc" >/dev/null
fi
mkdir -p "$ROOTFS/root/.ssh"
cat "$KEYDIR/id_ed25519.pub" >> "$ROOTFS/root/.ssh/authorized_keys"
sort -u "$ROOTFS/root/.ssh/authorized_keys" -o "$ROOTFS/root/.ssh/authorized_keys"
chmod 600 "$ROOTFS/root/.ssh/authorized_keys"

install -m 0755 "$HERE/pc-bot.py" "$HOME/.local/bin/pc-bot" 2>/dev/null || {
  mkdir -p "$HOME/.local/bin"; install -m 0755 "$HERE/pc-bot.py" "$HOME/.local/bin/pc-bot"; }

cat <<EOF

Taiyar. Ab do raaste:

1) TELEGRAM (sabse aasan, phone se)
   - Telegram me @BotFather -> /newbot -> token milega
   - export PC_BOT_TOKEN='<token>'
   - export PC_BOT_OWNER='<tumhara id>'   (bot ko /id bhejo, wo bata dega)
   - pc-bot
   Phir phone se koi bhi command bhejo - pc ke andar chalegi.

2) SSH (bina bot ke, seedha login)
   - private key: $KEYDIR/id_ed25519  (ise phone par le jao, kisi ko na do)
   - PC par sshd chalao:  sudo systemctl enable --now ssh
   - phone se:  ssh -i id_ed25519 -p 22 <user>@<pc-ka-ip>
   - ghar ke bahar se: Tailscale lagao dono par (free) - phir IP ki zaroorat nahi.
EOF
