#!/bin/bash
set -euo pipefail
ROOT=/srv/AuroraPlatformSDK
id aurora >/dev/null 2>&1 || useradd -m -s /bin/bash aurora
mkdir -p /home/aurora/tarballs
cp -n $ROOT/tarballs/*.7z /home/aurora/tarballs/ 2>/dev/null || true
chown -R aurora:aurora /home/aurora
cd /home/aurora
SDK=$ROOT/sdks/aurora_psdk/sdk-chroot
$SDK -u aurora bash -c '
  set -e
  cd ~
  sdk-assistant list || true
  sdk-assistant --non-interactive tooling create AuroraOS-5.2.1.200-base tarballs/Aurora_OS-5.2.1.200-Aurora_SDK_Tooling-x86_64.tar.7z
  sdk-assistant --non-interactive target create AuroraOS-5.2.1.200-base-aarch64 tarballs/Aurora_OS-5.2.1.200-Aurora_SDK_Target-aarch64.tar.7z
  sdk-assistant list
'
