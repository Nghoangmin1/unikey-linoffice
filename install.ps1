# Chạy trong Windows của LinOffice (do install.sh gọi): dịch UniKeySync.cs rồi cho chạy cùng Windows.
$dir = "$env:ProgramFiles\UniKey"; $exe = "$dir\UniKeySync.exe"; $new = "$env:TEMP\UniKeySync.exe"; $src = "$env:TEMP\UniKeySync.cs"
$ErrorActionPreference = 'Stop'
$msg = try {
    if (-not (Test-Path "$dir\UniKeyNT.exe")) { throw "chưa có $dir\UniKeyNT.exe, cài UniKey trước" }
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
    'OK'
} catch { "LOI $_" }
[IO.File]::WriteAllText("$PSScriptRoot\result.txt", $msg)
