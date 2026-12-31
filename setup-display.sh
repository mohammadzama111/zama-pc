#!/usr/bin/env bash
# setup-display.sh - pc ke andar asli desktop: X + window manager + taskbar + wallpaper + VNC.
# Iske baad `pc-display start` se screen chalti hai aur VNC (5901) par milti hai.
set -euo pipefail
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PC="${PC_BIN:-$HERE/pc}"

"$PC" 'export DEBIAN_FRONTEND=noninteractive
apt-get update -qq
apt-get install -y -qq --no-install-recommends \
  xvfb openbox tint2 x11vnc x11-apps xdotool x11-utils \
  feh imagemagick fonts-dejavu fonts-noto-core >/dev/null
apt-get clean'

cat > "$HERE/pc-display" <<'INNER'
#!/usr/bin/env bash
# pc-display start|stop|shot|theme - desktop chalao, band karo, screenshot lo, wallpaper lagao.
set -euo pipefail
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PC="${PC_BIN:-$HERE/pc}"
DISP="${PC_DISPLAY:-:1}"
GEOM="${PC_GEOM:-1280x720}"
WALL="/root/.zama/wall.png"

case "${1:-start}" in
  start)
    "$PC" "mkdir -p /tmp/.pcdisp /root/.zama
      pgrep -f 'Xvfb $DISP' >/dev/null || (Xvfb $DISP -screen 0 ${GEOM}x24 >/tmp/.pcdisp/xvfb.log 2>&1 &)
      sleep 2
      export DISPLAY=$DISP
      pgrep -x openbox >/dev/null || (openbox >/tmp/.pcdisp/ob.log 2>&1 &)
      sleep 1
      # tint2 ka default config hi use karo - custom rc ki zaroorat nahi
      pgrep -x tint2 >/dev/null || (tint2 >/tmp/.pcdisp/tint2.log 2>&1 &)
      sleep 1
      if [ ! -f $WALL ]; then
        convert -size 1280x720 gradient:'#0b1220-#2b3f5c' /tmp/.pcdisp/w1.png
        convert /tmp/.pcdisp/w1.png -fill '#1d4ed8' -draw 'circle 980,220 980,90' -blur 0x70 /tmp/.pcdisp/w2.png
        composite -blend 55 /tmp/.pcdisp/w2.png /tmp/.pcdisp/w1.png $WALL 2>/dev/null || cp /tmp/.pcdisp/w1.png $WALL
      fi
      feh --bg-fill $WALL >/dev/null 2>&1 || true
      pgrep -x x11vnc >/dev/null || (x11vnc -display $DISP -forever -shared -rfbport 5901 -nopw -bg >/tmp/.pcdisp/vnc.log 2>&1)
      echo 'display chalu: VNC 5901'"
    ;;
  theme)
    "$PC" "export DISPLAY=$DISP
      [ -f $WALL ] || { convert -size 1280x720 gradient:'#0b1220-#2b3f5c' /tmp/w1.png; convert /tmp/w1.png -fill '#1d4ed8' -draw 'circle 980,220 980,90' -blur 0x70 /tmp/w2.png; mkdir -p /root/.zama; composite -blend 55 /tmp/w2.png /tmp/w1.png $WALL 2>/dev/null || cp /tmp/w1.png $WALL; }
      feh --bg-fill $WALL && echo 'wallpaper laga'"
    ;;
  stop)
    "$PC" "pkill -x x11vnc; pkill -x tint2; pkill -x openbox; pkill -f 'Xvfb $DISP'; echo band"
    ;;
  shot)
    "$PC" "DISPLAY=$DISP import -window root /tmp/.pcdisp/shot.png && cp /tmp/.pcdisp/shot.png /mnt/downloads/pc-screen.png && echo /downloads/pc-screen.png"
    ;;
  *) echo "use: pc-display start|stop|shot|theme"; exit 2 ;;
esac
INNER
chmod +x "$HERE/pc-display"
mkdir -p "$HOME/.local/bin"
install -m 0755 "$HERE/pc-display" "$HOME/.local/bin/pc-display"
echo "setup-display taiyar (openbox + tint2 default + feh wallpaper + VNC)"
