# 只读导出：备份注册表（CurrentVersion 与 WindowsUpdate 相关）
# 不修改系统、不自动提权。中文输出。
# 用法：powershell -NoProfile -ExecutionPolicy Bypass -File backup_registry.ps1 -OutDir "D:\win11-backup"

param(
    [string]$OutDir = (Join-Path $env:USERPROFILE 'win11-oem-upgrade-backup')
)

$ErrorActionPreference = 'SilentlyContinue'
if (-not (Test-Path $OutDir)) { New-Item -ItemType Directory -Path $OutDir -Force | Out-Null }
$stamp = Get-Date -Format 'yyyyMMdd_HHmmss'

$targets = @(
    @{ Key = 'HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion'; File = "CurrentVersion_$stamp.reg" },
    @{ Key = 'HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\WindowsUpdate'; File = "WindowsUpdate_$stamp.reg" },
    @{ Key = 'HKLM\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate'; File = "WindowsUpdatePolicy_$stamp.reg" }
)

Write-Host '===== 导出注册表（只读） ====='
foreach ($t in $targets) {
    $out = Join-Path $OutDir $t.File
    $r = & reg.exe export $t.Key $out /y 2>&1
    if (Test-Path $out) {
        Write-Host ("已导出 : {0}" -f $out)
    } else {
        Write-Host ("未导出 : {0} （键可能不存在）" -f $t.Key)
    }
}
Write-Host ''
Write-Host ("备份目录 : {0}" -f $OutDir)
Write-Host '提示：仅导出，未修改任何注册表项。'
