#!/bin/bash
# Запуск собранной aarch64-версии игры на ПК: Aurora Platform SDK (sb2 + qemu) в WSL.
# Окно выводится через вложенный композитор Weston (программная отрисовка) поверх WSLg,
# звук — через PulseAudio WSLg. Запускать от root в WSL:
#   wsl -d Ubuntu-24.04 -u root -- bash /mnt/c/.../OmskVisualNovel/tools/run_on_pc.sh /mnt/c/.../OmskVisualNovel
set -euo pipefail
SRC=${1:?укажите путь к проекту}
W=${2:-405}
H=${3:-720}
TARGET=AuroraOS-5.2.1.200-base-aarch64
SDK=/srv/AuroraPlatformSDK/sdks/aurora_psdk/sdk-chroot
RPM=$(ls "$SRC"/RPMS/ru.example.OmskVisualNovel-*.aarch64.rpm | tail -1)
XDG=/home/aurora/xdg

command -v weston >/dev/null || { apt-get update -qq; DEBIAN_FRONTEND=noninteractive apt-get install -y -qq weston >/dev/null; }
mkdir -p /home/aurora/run "$XDG" && chmod 700 "$XDG"
cp "$RPM" /home/aurora/run/game.rpm
chown -R aurora:aurora /home/aurora/run "$XDG"

# Окно-«телефон»: вложенный Weston внутри окна WSLg.
pkill -u aurora -x weston 2>/dev/null || true
sleep 1
su aurora -c "XDG_RUNTIME_DIR=$XDG WAYLAND_DISPLAY=/mnt/wslg/runtime-dir/wayland-0 \
  weston --backend=wayland --renderer=pixman --width=$W --height=$H --socket=omsk-0 --idle-time=0 \
  --shell=kiosk >/home/aurora/run/weston.log 2>&1 &"
for i in $(seq 20); do [ -S "$XDG/omsk-0" ] && break; sleep 0.5; done
[ -S "$XDG/omsk-0" ] || { echo "Weston не запустился:"; cat /home/aurora/run/weston.log; exit 1; }

"$SDK" -u aurora bash -c "
  sb2 -t $TARGET -m sdk-install -R rpm -U --force --nodeps ~/run/game.rpm
  sb2 -t $TARGET -m sdk-install -R rpm -q mesa-llvmpipe-dri-swrast-driver >/dev/null 2>&1 || \
    sb2 -t $TARGET -m sdk-install -R zypper --non-interactive in mesa-llvmpipe-dri-swrast-driver
  export XDG_RUNTIME_DIR=$XDG WAYLAND_DISPLAY=omsk-0
  export PULSE_SERVER=unix:/parentroot/mnt/wslg/PulseServer
  export QT_QPA_PLATFORM=wayland EGL_PLATFORM=wayland LIBGL_ALWAYS_SOFTWARE=1
  export QT_WAYLAND_DISABLE_WINDOWDECORATION=1 OMSK_DESKTOP_PREVIEW=1
  export QT_LOGGING_RULES='org.sailfishos.*=false;qt.qpa.*=false'
  cd ~
  sb2 -t $TARGET /usr/bin/ru.example.OmskVisualNovel
" 2>&1 | grep -v -E '^Mounting|machine ID|bus connection|Last login' || true

pkill -u aurora -x weston 2>/dev/null || true
