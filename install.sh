#!/bin/bash
# Cài UniKeySync vào Windows của LinOffice, để UniKey trong Word/Excel dùng chung V/E với Ubuntu.
# Cần có sẵn UniKey 4.6 RC2 64-bit trong máy ảo, ở C:\Program Files\UniKey.
set -euo pipefail
APP=io.github.eylenburg.LinOffice
SHARE=$HOME/.var/app/$APP/data/linoffice/unikey-sync   # trong Windows là \\tsclient\linoffice\unikey-sync
# Windows chỉ cho một phiên: kết nối mới sẽ đóng cửa sổ Office đang mở.
if pgrep -x xfreerdp3 >/dev/null; then echo "Office đang mở. Lưu bài, đóng Office rồi chạy lại."; exit 1; fi
[ -f ~/.config/unikey-vn/mode ] || echo "Chú ý: chưa có ~/.config/unikey-vn/mode, V/E sẽ chưa đồng bộ cho tới khi cài bản unikey-ubuntu có file này."
cd "$(dirname "$0")"
mkdir -p "$SHARE"; trap 'rm -f "$SHARE"/{UniKeySync.cs,install.ps1,result.txt}; rmdir "$SHARE"' EXIT
cp UniKeySync.cs install.ps1 "$SHARE/"
timeout 90 flatpak run --command=linoffice $APP manual \
    'C:\Windows\System32\WindowsPowerShell\v1.0\powershell.exe,cmd:-WindowStyle Hidden -ExecutionPolicy Bypass -File \\tsclient\linoffice\unikey-sync\install.ps1' >/dev/null 2>&1 &
for _ in $(seq 90); do [ -s "$SHARE/result.txt" ] && break; sleep 1; done
R=$(cat "$SHARE/result.txt" 2>/dev/null || echo "LOI Windows không trả lời")
[ "$R" = OK ] || { echo "${R/#LOI/Lỗi:}"; exit 1; }
echo "Đã cài. V/E giờ dùng chung giữa Ubuntu và Office."
