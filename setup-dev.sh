#!/usr/bin/env bash
# setup-dev.sh - pc ke andar saari coding languages + build tools ek saath.
set -euo pipefail
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PC="${PC_BIN:-$HERE/pc}"

"$PC" 'export DEBIAN_FRONTEND=noninteractive
apt-get update -qq
apt-get install -y -qq --no-install-recommends \
  build-essential gcc g++ make cmake pkg-config autoconf automake libtool \
  python3 python3-pip python3-venv python3-dev \
  nodejs npm \
  php-cli php-mbstring \
  ruby ruby-dev \
  golang-go \
  rustc cargo \
  default-jdk-headless \
  lua5.4 perl \
  sqlite3 \
  git curl wget unzip zip xz-utils tar \
  vim nano tmux htop tree ripgrep fd-find \
  jq bc file \
  imagemagick ffmpeg \
  pandoc poppler-utils qpdf \
  ca-certificates openssh-client rsync >/dev/null
apt-get clean'

echo "==> node 20 (best effort; na mile to distro wala node)"
"$PC" 'curl -fsSL https://deb.nodesource.com/setup_20.x -o /tmp/ns.sh 2>/dev/null && bash /tmp/ns.sh >/dev/null 2>&1 && apt-get install -y -qq nodejs >/dev/null 2>&1 && echo "node 20 laga" || echo "nodesource nahi chala, distro node hi rahega"' || true

echo "==> versions"
"$PC" 'echo "gcc      $(gcc -dumpversion)"
echo "g++      $(g++ -dumpversion)"
echo "python   $(python3 -V 2>&1 | cut -d" " -f2)"
echo "node     $(node -v 2>/dev/null || echo -)"
echo "npm      $(npm -v 2>/dev/null || echo -)"
echo "php      $(php -r "echo PHP_VERSION;" 2>/dev/null || echo -)"
echo "ruby     $(ruby -v 2>/dev/null | cut -d" " -f2 || echo -)"
echo "go       $(go version 2>/dev/null | cut -d" " -f3 || echo -)"
echo "rust     $(rustc --version 2>/dev/null | cut -d" " -f2 || echo -)"
echo "java     $(java -version 2>&1 | head -1 | cut -d"\"" -f2 || echo -)"
echo "perl     $(perl -e "print \$^V" 2>/dev/null || echo -)"
echo "lua      $(lua5.4 -v 2>/dev/null | cut -d" " -f2 || echo -)"
echo "sqlite   $(sqlite3 --version 2>/dev/null | cut -d" " -f1 || echo -)"'
