# 只读：检查 Windows 11 激活状态
# 不修改系统、不自动提权。中文输出。
# 用法：powershell -NoProfile -ExecutionPolicy Bypass -File check_activation.ps1

$ErrorActionPreference = 'SilentlyContinue'
$cv = 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion'
$cvp = Get-ItemProperty -Path $cv

Write-Host '===== 版本信息 ====='
Write-Host ("ProductName : {0}" -f $cvp.ProductName)
Write-Host ("EditionID : {0}" -f $cvp.EditionID)
Write-Host ("DisplayVersion : {0}" -f $cvp.DisplayVersion)

Write-Host ''
Write-Host '===== 许可证状态 ====='
$sls = Get-CimInstance -ClassName SoftwareLicensingService
Write-Host ("LicenseStatus : {0}" -f $sls.LicenseStatus)
Write-Host ("OEM 密钥存在 : {0}" -f ([bool]$sls.OA3xOriginalProductKey))

Write-Host ''
Write-Host '===== slmgr /dlv 关键字段（只读） ====='
$dlv = cscript.exe //nologo "$env:SystemRoot\System32\slmgr.vbs" /dlv 2>$null
$dlv | Select-String -Pattern 'Name|Description|License Status|Error|Product Key Channel|Activation' | ForEach-Object {
    Write-Host $_.Line.Trim()
}

Write-Host ''
Write-Host '===== 提示 ====='
Write-Host '仅检查，未做任何修改。若激活失败，请参考技能文档的 SKU 错配恢复流程。'
