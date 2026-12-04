# SELFPI MT5: 4K kernel compatibility

The live Pi 5 runs a 16 KiB page-size kernel. Wine 11.18 x86_64 under Box64 reached wine --version, but wineboot --init failed section mapping and segfaulted. This is the known Box64/Wine page-size boundary, not a Dropbox transfer or noexec issue.

Raspberry Pi's supported kernel8.img provides a 4 KiB page-size kernel on Pi 5. The matching /lib/modules/6.18.65+rpt-rpi-v8 tree exists. Current kernel_2712.img remains preserved.

- Exact current /boot/firmware/config.txt was copied to a user-space backup and Dropbox, SHA-256 90a446821551a9df109ec1a77a79f6518fe974517d982d371c5e9efd6bbc98c3.
- The Dropbox-transmitted switch script has a read-only preflight, guarded apply, and rollback.
- Read-only preflight passed; config remains unchanged.
- Apply/reboot have not occurred because sudo requires interactive authentication.
- MT5 is not yet installed or running; no broker login or order execution.
