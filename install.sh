#!/bin/bash
# Cài UniKey (nếu chưa có) và UniKeySync vào Windows của LinOffice, để gõ tiếng Việt trong Word/Excel
# với V/E dùng chung với Ubuntu.
set -euo pipefail
APP=io.github.eylenburg.LinOffice
URL=https://www.unikey.org/assets/release/unikey46RC2-230919-win64.zip
SHA=667b8d31b0d85fdc2ca17d54c4eab870ba7269063c1dd53acec7897a97af04e3
SHARE=$HOME/.var/app/$APP/data/linoffice/unikey-sync   # trong Windows là \\tsclient\linoffice\unikey-sync
# Windows chỉ cho một phiên: kết nối mới sẽ đóng cửa sổ Office đang mở.
if pgrep -x xfreerdp3 >/dev/null; then echo "Office đang mở. Lưu bài, đóng Office rồi chạy lại."; exit 1; fi
[ -f ~/.config/unikey-vn/mode ] || echo "Chú ý: chưa có ~/.config/unikey-vn/mode, V/E sẽ chưa đồng bộ cho tới khi cài bản unikey-ubuntu có file này."
cd "$(dirname "$0")"
mkdir -p "$SHARE"; trap 'rm -f "$SHARE"/{UniKeySync.cs,install.ps1,result.txt,unikey.zip,UniKeyNT.exe,keymap.txt}; rmdir "$SHARE"' EXIT
cp UniKeySync.cs install.ps1 "$SHARE/"
# Không tải được cũng chưa sao: Windows có thể đã có sẵn UniKey.
if curl -fsSL --max-time 60 -o "$SHARE/unikey.zip" "$URL"; then
    echo "$SHA  $SHARE/unikey.zip" | sha256sum -c --quiet - || { echo "Lỗi: file tải từ unikey.org không đúng bản đã kiểm tra."; exit 1; }
    python3 -m zipfile -e "$SHARE/unikey.zip" "$SHARE"
fi
timeout 90 flatpak run --command=linoffice $APP manual \
    'C:\Windows\System32\WindowsPowerShell\v1.0\powershell.exe,cmd:-WindowStyle Hidden -ExecutionPolicy Bypass -File \\tsclient\linoffice\unikey-sync\install.ps1' >/dev/null 2>&1 &
for _ in $(seq 90); do [ -s "$SHARE/result.txt" ] && break; sleep 1; done
R=$(cat "$SHARE/result.txt" 2>/dev/null || echo "LOI Windows không trả lời")
case $R in
    "OK moi")  echo "Đã cài UniKey và UniKeySync. V/E giờ dùng chung giữa Ubuntu và Office." ;;
    "OK san")  echo "Đã cài UniKeySync, giữ nguyên UniKey đang có. V/E giờ dùng chung giữa Ubuntu và Office." ;;
    "OK khac") echo "Đã cài UniKeySync, nhưng UniKey trong Windows không phải bản 4.6 RC2 64-bit nên V/E sẽ không đồng bộ." ;;
    *)         echo "${R/#LOI/Lỗi:}"; exit 1 ;;
esac
