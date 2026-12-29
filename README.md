# UniKeySync cho LinOffice

Gõ tiếng Việt trong Word, Excel của [LinOffice](https://github.com/eylenburg/linoffice) với V/E dùng chung giữa Ubuntu và Windows:
bấm **Ctrl+Shift** ở bên nào thì bên kia cũng đổi theo.

LinOffice chạy Office trong máy ảo Windows và gửi thẳng mã phím vào đó, nên bộ gõ của Ubuntu không có tác dụng trong Word.
Phải có UniKey chạy trong Windows, và UniKeySync giữ nó cùng chế độ với bộ gõ bên ngoài.

## Cần có
- LinOffice bản Flatpak (đã thử với 3.3.0, Windows 11 25H2).
- Trên Ubuntu: [unikey-ubuntu](https://github.com/Nghoangmin1/unikey-ubuntu), bản có ghi file `~/.config/unikey-vn/mode`.

## Cài đặt
Lưu bài và đóng Office trước, vì Windows chỉ cho một phiên kết nối.

```sh
git clone https://github.com/Nghoangmin1/unikey-linoffice.git
unikey-linoffice/install.sh
```

Lệnh này làm hai việc trong Windows:
1. Cài [UniKey](https://www.unikey.org) 4.6 RC2 64-bit nếu chưa có: tải từ unikey.org, kiểm tra SHA-256, đặt sẵn Telex, Unicode,
   Ctrl+Shift và chạy cùng Windows. Nếu `C:\Program Files\UniKey` đã có UniKey thì giữ nguyên cả bản cài lẫn cấu hình;
   khi đó phím chuyển nên là Ctrl+Shift và `PerAppMode=0` trong `HKCU\Software\PkLong\UniKey`.
2. Cài UniKeySync.

Mã C# được dịch ngay trong Windows bằng trình dịch có sẵn của .NET Framework. Repo không kèm file chạy nào, kể cả của UniKey.

## Cách hoạt động
Hai bên dùng chung file `~/.config/unikey-vn/mode`, chứa một chữ `V` hoặc `E`. Windows thấy nó qua `\\tsclient\home`.
UniKeySync xem file 10 lần mỗi giây; bên nào đổi sau thì bên kia theo, lúc mới kết nối thì theo Ubuntu.

UniKey không có giao diện cho chương trình khác, nên UniKeySync đọc biến V/E trong bộ nhớ của nó và đổi bằng thông điệp
"bấm vào biểu tượng khay". Địa chỉ biến chỉ đúng với bản 4.6 RC2 64-bit (kiểm tra bằng SHA-256).
Gặp bản khác thì UniKeySync không làm gì, UniKey vẫn gõ bình thường.

## Gỡ
Chạy trong PowerShell của Windows:

```powershell
Stop-Process -Name UniKeySync
Remove-ItemProperty HKCU:\Software\Microsoft\Windows\CurrentVersion\Run UniKeySync
Remove-Item "$env:ProgramFiles\UniKey\UniKeySync.exe"
```

Gỡ luôn cả UniKey:

```powershell
Stop-Process -Name UniKeyNT
Remove-ItemProperty HKCU:\Software\Microsoft\Windows\CurrentVersion\Run UniKey
Remove-Item -Recurse "$env:ProgramFiles\UniKey", HKCU:\Software\PkLong\UniKey
```

Đây là công cụ viết riêng, không thuộc dự án UniKey hay LinOffice.
