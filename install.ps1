# Chạy trong Windows của LinOffice (do install.sh gọi): cài UniKey nếu chưa có, dịch UniKeySync.cs,
# rồi cho cả hai chạy cùng Windows.
$dir = "$env:ProgramFiles\UniKey"; $exe = "$dir\UniKeySync.exe"; $new = "$env:TEMP\UniKeySync.exe"; $src = "$env:TEMP\UniKeySync.cs"
$run = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Run'; $cfg = 'HKCU:\Software\PkLong\UniKey'
$known = 'B732B1C198E7B0EBFCB0EF2F5D99F1888B5900460C1FA36EA27D47E8386684B1'   # UniKeyNT.exe 4.6 RC2 64-bit
$ErrorActionPreference = 'Stop'

function Install-UniKey {
    if (-not (Test-Path "$PSScriptRoot\UniKeyNT.exe")) { throw 'chưa có UniKey trong Windows và không tải được từ unikey.org' }
    New-Item -ItemType Directory $dir -Force | Out-Null
    Copy-Item "$PSScriptRoot\UniKeyNT.exe", "$PSScriptRoot\keymap.txt" $dir -Force
    if ((Get-FileHash "$dir\UniKeyNT.exe").Hash -ne $known) { Remove-Item "$dir\UniKeyNT.exe"; throw 'chép UniKey vào Windows bị hỏng' }
    # Thiếu một mục là UniKey bỏ hết cấu hình, nên phải đủ cả. Mục nào có sẵn thì giữ.
    $want = [ordered]@{
        ShowDlg = 0; Vietnamese = 1; InputMethod = 0; CodeTable = 0; SwitchKey = 0   # Telex, Unicode, Ctrl+Shift
        FreeMarking = 1; ModernStyle = 0; SpellCheckEnabled = 1; AutoNonVnRestore = 1; PerAppMode = 0
        MacroEnabled = 0; AlwaysMacro = 0; AutoUpcaseMacro = 1; MacroPath = "$env:APPDATA\ukmacro.txt"
        VietGUI = 1; Notification = 0; SoundOnSwitch = 0; AutoUpdate = 0; UseIME = 0
        InConvCharset = 0; OutConvCharset = 0; ClipboardConvert = 0; UseUnicodeClipboard = 0
    }
    if (-not (Test-Path $cfg)) { New-Item $cfg -Force | Out-Null }
    $have = (Get-Item $cfg).Property
    foreach ($n in $want.Keys) {
        if ($have -contains $n) { continue }
        $type = if ($want[$n] -is [string]) { 'String' } else { 'DWord' }
        New-ItemProperty $cfg $n -PropertyType $type -Value $want[$n] | Out-Null
    }
    New-ItemProperty $run UniKey -Value "`"$dir\UniKeyNT.exe`"" -Force | Out-Null
    Start-Process "$dir\UniKeyNT.exe"
}

$msg = try {
    $fresh = -not (Test-Path "$dir\UniKeyNT.exe")
    if ($fresh) { Install-UniKey }
    Copy-Item "$PSScriptRoot\UniKeySync.cs" $src -Force
    $o = & "$env:windir\Microsoft.NET\Framework64\v4.0.30319\csc.exe" /nologo /target:winexe /platform:x64 /optimize "/out:$new" $src
    if ($LASTEXITCODE) { throw "không dịch được: $o" }
    Get-Process UniKeySync -ErrorAction SilentlyContinue | Stop-Process -Force
    Start-Sleep -Milliseconds 300
    Copy-Item $new $exe -Force
    Remove-Item $new, $src
    New-ItemProperty 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Run' UniKeySync -Value "`"$exe`"" -Force | Out-Null
    Start-Process $exe
    Start-Sleep 1
    if (-not (Get-Process UniKeySync -ErrorAction SilentlyContinue)) { throw 'UniKeySync không chạy được' }
    if ($fresh) { 'OK moi' }
    elseif ((Get-FileHash "$dir\UniKeyNT.exe").Hash -eq $known) { 'OK san' }
    else { 'OK khac' }
} catch { "LOI $_" }
[IO.File]::WriteAllText("$PSScriptRoot\result.txt", $msg)

# UniKey bật từ script này giữ kết nối RDP mở mãi. Đăng xuất thì lần mở Office sau nó tự chạy như thường,
# nhưng nếu Office còn chạy ngầm (có thể còn bài chưa lưu) thì để yên.
if ($fresh -and $msg -like 'OK*' -and -not (Get-Process WINWORD, EXCEL, POWERPNT, ONENOTE, OUTLOOK -ErrorAction SilentlyContinue)) {
    Start-Sleep 1
    logoff
}
