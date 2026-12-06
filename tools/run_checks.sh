#!/bin/bash
# Полная проверка проекта на aarch64 через Aurora Platform SDK в WSL:
#   1) сборка RPM (mb2), 2) проверка пакета, 3) загрузка всех QML с настоящим Silica,
#   4) тест логики (все пути выборов, сохранение/загрузка), 5) скриншоты (Weston без экрана).
# Запуск от root в WSL (путь к проекту — в формате /mnt/c/...):
#   wsl -d Ubuntu-24.04 -u root -- bash /mnt/c/.../omsk-visual-novel/tools/run_checks.sh /mnt/c/.../omsk-visual-novel
# Ключ --no-shots пропускает скриншоты (они самые долгие: ~5 минут под эмуляцией).
set -uo pipefail
SRC=${1:?укажите путь к проекту}
SHOTS=1
[ "${2:-}" = "--no-shots" ] && SHOTS=0
T=AuroraOS-5.2.1.200-base-aarch64
SDK=/srv/AuroraPlatformSDK/sdks/aurora_psdk/sdk-chroot
DST=/home/aurora/projects/OmskVisualNovel
WORK=/home/aurora/checks
FILTER='^Mounting|machine ID|bus connection|Last login'

mkdir -p /home/aurora/projects "$WORK"
rsync -a --delete --exclude build --exclude RPMS --exclude .mb2 --exclude .git "$SRC/" "$DST/"
cp "$SRC"/tools/tests/*.cpp "$WORK/"
chown -R aurora:aurora /home/aurora/projects "$WORK"

echo "######## BUILD"
"$SDK" -u aurora bash -c "cd ~/projects/OmskVisualNovel && mb2 --target $T build" > "$WORK/build.log" 2>&1
grep -E "Wrote:|error:|: E: |: W: " "$WORK/build.log"
RPM=$(ls "$DST"/RPMS/*.aarch64.rpm 2>/dev/null | tail -1)
[ -n "$RPM" ] || { echo "Сборка не удалась, см. $WORK/build.log"; exit 1; }
rpm -qpi "$RPM" 2>/dev/null | grep -E "Architecture|Size"
rm -rf /tmp/omsk_rpm && mkdir /tmp/omsk_rpm && (cd /tmp/omsk_rpm && rpm2cpio "$RPM" | cpio -idm 2>/dev/null && file usr/bin/ru.example.OmskVisualNovel | cut -d, -f1-2)
mkdir -p "$SRC/RPMS" && cp "$RPM" "$SRC/RPMS/"

echo "######## QML CHECK / LOGIC TEST"
"$SDK" -u aurora bash -c "
  P=~/projects/OmskVisualNovel
  cd ~/checks
  sb2 -t $T g++ -std=gnu++14 -fPIC qmlcheck.cpp -o qmlcheck \$(sb2 -t $T pkg-config --cflags --libs Qt5Qml Qt5Gui) 2>&1 | grep -E error
  (cd \$P && QT_QPA_PLATFORM=minimal QT_LOGGING_RULES='org.sailfishos.*=false' sb2 -t $T ~/checks/qmlcheck qml 2>&1 | grep -E 'OK|FAIL|failures|   ')
  sb2 -t $T /usr/lib/qt5/bin/moc \$P/src/GameController.h -o moc_GameController.cpp
  sb2 -t $T /usr/lib/qt5/bin/moc \$P/src/SaveManager.h -o moc_SaveManager.cpp
  sb2 -t $T g++ -std=gnu++14 -fPIC -I\$P/src test_game.cpp \$P/src/GameController.cpp \$P/src/SaveManager.cpp moc_GameController.cpp moc_SaveManager.cpp -o test_game \$(sb2 -t $T pkg-config --cflags --libs Qt5Core) 2>&1 | grep -E error
  QT_LOGGING_RULES='*.warning=false' sb2 -t $T ./test_game \$P 2>&1 | tail -20
" 2>&1 | grep -v -E "$FILTER"

[ "$SHOTS" = 1 ] || exit 0
echo "######## SCREENSHOTS"
command -v weston >/dev/null || DEBIAN_FRONTEND=noninteractive apt-get install -y -qq weston >/dev/null
XDG=/home/aurora/xdg
mkdir -p "$XDG" "$WORK/shots" && chmod 700 "$XDG" && chown aurora:aurora "$XDG" "$WORK/shots"
pkill -u aurora -f "socket=checks-0" 2>/dev/null; sleep 1
su aurora -c "XDG_RUNTIME_DIR=$XDG weston --backend=headless --renderer=pixman --width=960 --height=960 --socket=checks-0 --idle-time=0 > $WORK/weston.log 2>&1 &"
sleep 3
"$SDK" -u aurora bash -c "
  P=~/projects/OmskVisualNovel
  cd ~/checks
  sb2 -t $T -m sdk-install -R rpm -q mesa-llvmpipe-dri-swrast-driver >/dev/null 2>&1 || \
    sb2 -t $T -m sdk-install -R zypper --non-interactive in mesa-llvmpipe-dri-swrast-driver >/dev/null
  sb2 -t $T g++ -std=gnu++14 -fPIC -I\$P/src shots.cpp \$P/src/GameController.cpp \$P/src/SaveManager.cpp moc_GameController.cpp moc_SaveManager.cpp -o shots_run \$(sb2 -t $T pkg-config --cflags --libs Qt5Quick Qt5Qml Qt5Gui) 2>&1 | grep -E error
  rm -f shots/*.png
  XDG_RUNTIME_DIR=$XDG WAYLAND_DISPLAY=checks-0 QT_QPA_PLATFORM=wayland EGL_PLATFORM=wayland LIBGL_ALWAYS_SOFTWARE=1 \
    QT_WAYLAND_DISABLE_WINDOWDECORATION=1 QT_LOGGING_RULES='org.sailfishos.*=false;qt.qpa.*=false' \
    timeout 900 sb2 -t $T ./shots_run \$P ~/checks/shots 2>&1 | grep -E 'saved|FAIL|JS|QML'
" 2>&1 | grep -v -E "$FILTER"
pkill -u aurora -f "socket=checks-0" 2>/dev/null
mkdir -p "$SRC/docs/screenshots" && cp "$WORK"/shots/*.png "$SRC/docs/screenshots/"
