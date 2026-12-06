#!/bin/bash
# Установка Aurora Platform SDK 5.2.1.200 + tooling + aarch64 target (запускается от root в WSL).
set -euo pipefail
export DEBIAN_FRONTEND=noninteractive
apt-get update -qq
apt-get install -y -qq p7zip-full bzip2 rsync file rpm >/dev/null

ROOT=/srv/AuroraPlatformSDK
TB=$ROOT/tarballs
PSDK_DIR=$ROOT/sdks/aurora_psdk
mkdir -p "$TB" "$PSDK_DIR" "$ROOT/projects"
# Папка со скачанными архивами SDK (Windows-путь в виде /mnt/c/...), первый аргумент скрипта.
SRC_TB=${1:?укажите папку с архивами Aurora_OS-5.2.1.200-*, например /mnt/c/Users/<user>/AuroraPlatformSDK/tarballs}
cp -vn "$SRC_TB"/Aurora_OS-5.2.1.200-* "$TB"/

if [ ! -x "$PSDK_DIR/sdk-chroot" ]; then
  tar --numeric-owner -p -xjf "$TB/Aurora_OS-5.2.1.200-Aurora_Platform_SDK_Chroot-x86_64.tar.bz2" --checkpoint=.2000 -C "$PSDK_DIR"
  echo
fi
ls "$PSDK_DIR" | head -30
echo "sdk-chroot: $(ls -l $PSDK_DIR/sdk-chroot 2>/dev/null || echo missing)"
