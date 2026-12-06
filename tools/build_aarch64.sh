#!/bin/bash
# Сборка RPM для AArch64 через Aurora Platform SDK в WSL.
# Запуск из PowerShell (путь к проекту — в формате /mnt/c/...):
#   wsl -d Ubuntu-24.04 -u root -- bash /mnt/c/.../OmskVisualNovel/tools/build_aarch64.sh /mnt/c/.../OmskVisualNovel
# Требует установленных PSDK (tools/psdk_setup.sh) и цели (tools/psdk_targets.sh).
set -euo pipefail
SRC=${1:?укажите путь к проекту}
TARGET=AuroraOS-5.2.1.200-base-aarch64
DST=/home/aurora/projects/OmskVisualNovel
mkdir -p "$(dirname "$DST")"
rsync -a --delete --exclude RPMS --exclude tools --exclude .git --exclude build --exclude .mb2 "$SRC/" "$DST/"
chown -R aurora:aurora /home/aurora/projects
cd "$DST"
/srv/AuroraPlatformSDK/sdks/aurora_psdk/sdk-chroot -u aurora bash -c "cd ~/projects/OmskVisualNovel && mb2 --target $TARGET build"
mkdir -p "$SRC/RPMS"
cp -v "$DST"/RPMS/*.aarch64.rpm "$SRC/RPMS/"
