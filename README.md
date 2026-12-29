# Gõ tiếng Việt trong LinOffice

Cài [UniKey](https://www.unikey.org) vào Word, Excel của [LinOffice](https://github.com/eylenburg/linoffice) bằng một lệnh,
và cho chế độ Việt/Anh (V/E) dùng chung với Ubuntu: bấm **Ctrl+Shift** ở bên nào thì bên kia cũng đổi theo.

**Vì sao cần:** LinOffice chạy Microsoft Office trong một máy ảo Windows và gửi thẳng mã phím vào đó.
Bộ gõ của Ubuntu (IBus, Fcitx) không chen vào được, nên gõ Telex trong Word chỉ ra `tieengs vieetj`.

## Cần có
- LinOffice bản Flatpak, đã cài xong Office. Đã thử với LinOffice 3.3.0, Windows 11 25H2, Ubuntu 26.04.
- Để V/E dùng chung: bộ gõ [unikey-ubuntu](https://github.com/Nghoangmin1/unikey-ubuntu) trên Ubuntu.
  Dùng bộ gõ khác thì vẫn gõ được trong Office, chỉ là V/E hai bên không theo nhau.

## Cài đặt
Lưu bài và **đóng Office trước**: Windows chỉ cho một kết nối, cài lúc đang mở sẽ làm đóng cửa sổ.

```sh
git clone https://github.com/Nghoangmin1/unikey-linoffice.git
unikey-linoffice/install.sh
```

Mở lại Word là gõ được. Bộ cài làm hai việc trong Windows:

1. **Cài UniKey 4.6 RC2 64-bit** nếu chưa có: tải từ unikey.org, kiểm tra SHA-256, đặt sẵn Telex, bảng mã Unicode,
   Ctrl+Shift để đổi V/E, và tự chạy cùng Windows. Nếu đã có UniKey ở `C:\Program Files\UniKey` thì giữ nguyên cả cấu hình.
2. **Cài UniKeySync**, chương trình nhỏ chạy ngầm để giữ V/E hai bên giống nhau.

Repo không kèm file chạy nào: UniKey tải từ trang gốc, UniKeySync được dịch từ `UniKeySync.cs` ngay trong Windows.

## Sử dụng
- **Ctrl+Shift**: đổi Việt/Anh, trong Office hay ngoài Ubuntu đều được. Đang ở Word thì xem chữ V/E trên thanh trên cùng của Ubuntu.
- Ngay sau khi mở Office, UniKey cần vài giây để khởi động; mấy chữ đầu có thể chưa có dấu.

## Khi có trục trặc
| Hiện tượng | Cách xử lý |
|---|---|
| `Office đang mở…` dù đã đóng Office | Đợi khoảng 20 giây cho kết nối đóng hẳn rồi chạy lại |
| Gõ được tiếng Việt nhưng V/E không theo nhau | Kiểm tra trên Ubuntu có file `~/.config/unikey-vn/mode`, và UniKey đúng bản 4.6 RC2 64-bit |
| Đã có UniKey từ trước, V/E không theo nhau | Đặt phím chuyển là Ctrl+Shift và `PerAppMode=0` trong `HKCU\Software\PkLong\UniKey` |

Đã thử trong Word và Excel; PowerPoint, Outlook, OneNote thì chưa.

## Cách hoạt động
Hai bên dùng chung file `~/.config/unikey-vn/mode`, chứa một chữ `V` hoặc `E`. LinOffice chia sẻ sẵn thư mục nhà nên Windows
thấy file này ở `\\tsclient\home`. UniKeySync xem file 10 lần mỗi giây; bên nào đổi sau thì bên kia theo, lúc mới kết nối thì theo Ubuntu.

UniKey không có giao diện cho chương trình khác, nên UniKeySync đọc biến V/E trong bộ nhớ của UniKey và đổi nó bằng thông điệp
"bấm vào biểu tượng khay". Địa chỉ biến chỉ đúng với bản 4.6 RC2 64-bit, được nhận ra bằng SHA-256. Gặp bản khác thì UniKeySync
không làm gì, UniKey vẫn gõ bình thường. UniKeySync không đọc phím gõ và không tự kết nối mạng.

## Gỡ
Mở PowerShell của Windows (đóng Office trước):

```sh
flatpak run --command=linoffice io.github.eylenburg.LinOffice manual powershell.exe
```

Gỡ UniKeySync:

```powershell
Stop-Process -Name UniKeySync
Remove-ItemProperty HKCU:\Software\Microsoft\Windows\CurrentVersion\Run UniKeySync
Remove-Item "$env:ProgramFiles\UniKey\UniKeySync.exe"
```

Muốn gỡ cả UniKey thì chạy tiếp:

```powershell
Stop-Process -Name UniKeyNT
Remove-ItemProperty HKCU:\Software\Microsoft\Windows\CurrentVersion\Run UniKey
Remove-Item -Recurse "$env:ProgramFiles\UniKey", HKCU:\Software\PkLong\UniKey
```

---
Công cụ viết riêng, không thuộc dự án UniKey hay LinOffice.
