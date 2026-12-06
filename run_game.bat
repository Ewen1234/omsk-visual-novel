@echo off
rem Run the aarch64 build of the game on this PC (Aurora SDK in WSL + WSLg window).
rem The first start takes about 30 seconds: the ARM code runs under qemu emulation.
chcp 65001 >nul
set "HERE=%~dp0"
wsl -d Ubuntu-24.04 -u root -e bash -c "p=$(wslpath '%HERE:~0,-1%'); tr -d '\r' < \"$p/tools/run_on_pc.sh\" > /tmp/omsk_run.sh && bash /tmp/omsk_run.sh \"$p\""
if errorlevel 1 pause
