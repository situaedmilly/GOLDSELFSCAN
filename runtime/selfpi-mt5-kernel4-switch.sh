#!/usr/bin/env bash
set -euo pipefail
CONF=/boot/firmware/config.txt
USER_BACKUP=/home/selfadmin/OURSELF/mt5-bootstrap/config.txt.pre-4k-wine
ROOT_BACKUP=/boot/firmware/config.txt.pre-ourself-mt5-4k
MODE=${1:-preflight}
if [[ "$MODE" != "preflight" && ${EUID} -ne 0 ]]; then
  echo "Root required; requesting interactive sudo authentication." >&2
  exec sudo -- "$0" "$MODE"
fi
case "$MODE" in
 preflight)
  test -r "$CONF" && test -r "$USER_BACKUP"
  test -f /boot/firmware/kernel8.img
  test -d /lib/modules/6.18.65+rpt-rpi-v8
  test "$(getconf PAGE_SIZE)" = 16384
  cmp -s "$CONF" "$USER_BACKUP"
  echo "PREFLIGHT_PASS; no changes."
  ;;
 apply)
  test -f "$USER_BACKUP" && test -f /boot/firmware/kernel8.img
  test -d /lib/modules/6.18.65+rpt-rpi-v8
  test "$(getconf PAGE_SIZE)" = 16384
  cmp -s "$CONF" "$USER_BACKUP" || { echo "ABORT: config drift."; exit 3; }
  test ! -e "$ROOT_BACKUP" || { echo "ABORT: root backup exists."; exit 4; }
  cp -a "$CONF" "$ROOT_BACKUP"
  printf '\n# OURSELF MT5 Box64/Wine compatibility\nkernel=kernel8.img\n' >> "$CONF"
  grep -qx 'kernel=kernel8.img' "$CONF"
  sync
  echo "BOOT_CONFIG_APPLIED; backup=$ROOT_BACKUP; reboot separately."
  ;;
 rollback)
  test -f "$ROOT_BACKUP" || { echo "ABORT: backup missing."; exit 5; }
  cp -a "$ROOT_BACKUP" "$CONF"
  sync
  echo "BOOT_CONFIG_RESTORED; reboot required."
  ;;
 *) echo "Usage: $0 {preflight|apply|rollback}" >&2; exit 2;;
esac
