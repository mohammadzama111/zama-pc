#!/usr/bin/env bash
# setup.sh - ek dafa chalao. rootfs bana ke pc wrapper ko taiyar kar deta hai.
set -euo pipefail

BASE_URL="${PC_BASE_URL:-https://cdimage.ubuntu.com/ubuntu-base/releases/22.04/release/ubuntu-base-22.04.5-base-amd64.tar.gz}"
ROOTFS="${PC_ROOTFS:-$HOME/.local/share/zama-pc/rootfs}"
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

echo "==> check: unprivileged user namespaces"
if ! unshare -Urm true 2>/dev/null; then
  echo "FAIL: is machine par unprivileged user namespace band hai." >&2
  echo "Ubuntu/Debian par: sudo sysctl -w kernel.unprivileged_userns_clone=1" >&2
  echo "ya kernel.unprivileged_userns_clone=1 ko /etc/sysctl.d/ me daalo." >&2
  exit 1
fi

if [ -x "$ROOTFS/bin/bash" ]; then
  echo "==> rootfs pehle se maujood: $ROOTFS (dobara extract nahi karunga)"
else
  echo "==> Ubuntu 22.04 base download: $BASE_URL"
  curl -L --fail --retry 3 -o "$TMP/base.tar.gz" "$BASE_URL"
  mkdir -p "$ROOTFS"
  echo "==> extract: $ROOTFS"
  tar -xpf "$TMP/base.tar.gz" -C "$ROOTFS"
fi

echo "==> apt + dns theek karo"
cat > "$ROOTFS/etc/apt/apt.conf.d/99-zama-pc" <<'CONF'
APT::Sandbox::User "root";
Acquire::Check-Valid-Until "false";
CONF
if [ -s /etc/resolv.conf ]; then cp /etc/resolv.conf "$ROOTFS/etc/resolv.conf"; fi

echo "==> install: $HOME/.local/bin/pc aur pc-agent"
mkdir -p "$HOME/.local/bin"
install -m 0755 "$HERE/pc" "$HOME/.local/bin/pc"
install -m 0755 "$HERE/pc-agent" "$HOME/.local/bin/pc-agent"
case ":$PATH:" in
  *":$HOME/.local/bin:"*) ;;
  *) echo "NOTE: $HOME/.local/bin tumhare PATH me nahi hai. ~/.bashrc me ye line daalo:"; echo '  export PATH="$HOME/.local/bin:$PATH"' ;;
esac

echo "==> chown shim (user-namespace me dpkg ke liye zaroori)"
mkdir -p "$ROOTFS/usr/local/lib"
cat > "$ROOTFS/usr/local/lib/nochown.c" <<'CSRC'
/* nochown - user-namespace chroot me sirf uid/gid 0 mapped hota hai, is liye
   dpkg ka chown(uid!=0) EINVAL deta hai. Ye shim chown chup-chaap chhod deti hai. */
#define _GNU_SOURCE
#include <unistd.h>
#include <sys/types.h>
int chown(const char *p, uid_t o, gid_t g) { (void)p;(void)o;(void)g; return 0; }
int lchown(const char *p, uid_t o, gid_t g) { (void)p;(void)o;(void)g; return 0; }
int fchown(int fd, uid_t o, gid_t g) { (void)fd;(void)o;(void)g; return 0; }
int fchownat(int d, const char *p, uid_t o, gid_t g, int f) { (void)d;(void)p;(void)o;(void)g;(void)f; return 0; }
CSRC

echo "==> andar packages install (ek dafa, 2-4 minute)"
"$HOME/.local/bin/pc" 'export DEBIAN_FRONTEND=noninteractive
apt-get update -qq
apt-get install -y -qq --no-install-recommends build-essential >/dev/null
cd /usr/local/lib && gcc -shared -fPIC -O2 -o nochown.so nochown.c
export LD_PRELOAD=/usr/local/lib/nochown.so
apt-get install -y -qq --no-install-recommends \
  ca-certificates curl wget git jq nano less unzip zip xz-utils \
  python3 python3-pip ffmpeg >/dev/null
apt-get clean'

echo
echo "==> taiyar. test:"
"$HOME/.local/bin/pc" 'id -u; . /etc/os-release; echo "$PRETTY_NAME"; python3 -V; ffmpeg -version | head -1; jq --version'
