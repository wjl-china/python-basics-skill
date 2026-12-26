# 只读：检查 Windows 11 ARM64 系统状态
# 不修改系统、不自动提权。中文输出。
# 用法：powershell -NoProfile -ExecutionPolicy Bypass -File check_system_state.ps1

$ErrorActionPreference = 'SilentlyContinue'
$cv = 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion'

Write-Host '===== Windows 版本 ====='
$cvp = Get-ItemProperty -Path $cv
Write-Host ("ProductName : {0}" -f $cvp.ProductName)
Write-Host ("DisplayVersion : {0}" -f $cvp.DisplayVersion)
Write-Host ("CurrentBuild : {0}.{1}" -f $cvp.CurrentBuild, $cvp.UBR)
Write-Host ("EditionID : {0}" -f $cvp.EditionID)
Write-Host ("InstallationType : {0}" -f $cvp.InstallationType)

Write-Host ''
Write-Host '===== 处理器与内存 ====='
Write-Host ("CPU 架构 : {0}" -f $env:PROCESSOR_ARCHITECTURE)
$cs = Get-CimInstance -ClassName Win32_ComputerSystem
Write-Host ("内存(GB) : {0:N1}" -f ($cs.TotalPhysicalMemory / 1GB))

Write-Host ''
Write-Host '===== C 盘剩余空间 ====='
$d = Get-PSDrive -Name C
Write-Host ("C盘可用(GB) : {0:N1} / 总(GB) : {1:N1}" -f ($d.Free / 1GB), (($d.Free + $d.Used) / 1GB))

Write-Host ''
Write-Host '===== 是否存在升级临时目录 ====='
if (Test-Path 'C:\$WINDOWS.~BT') { Write-Host '存在 C:\$WINDOWS.~BT（可能有升级在进行）' } else { Write-Host '不存在 C:\$WINDOWS.~BT' }
if (Test-Path 'C:\$WINDOWS.~WS') { Write-Host '存在 C:\$WINDOWS.~WS' } else { Write-Host '不存在 C:\$WINDOWS.~WS' }

Write-Host ''
Write-Host '===== SetupHost / 更新服务状态 ====='
$setup = Get-Process -Name 'SetupHost' -ErrorAction SilentlyContinue
if ($setup) { Write-Host '警告：SetupHost 正在运行，请勿打断安装！' } else { Write-Host 'SetupHost 未运行' }
Get-Service -Name wuauserv, TrustedInstaller, BITS -ErrorAction SilentlyContinue | ForEach-Object {
    Write-Host ("{0} : {1}" -f $_.Name, $_.Status)
}
