<#
.SYNOPSIS
    GitHub 加速自动路由下载器（Windows 11 ARM64 / PowerShell 5.1+，无需管理员权限）。

.DESCRIPTION
    读取 mirrors.json 的加速前缀，先用短请求探测（HEAD + Range 0-65535，超时 5 秒）
    选出最快可用节点，再用 curl.exe（或 aria2c）断点续传下载；节点失败或停滞时
    保留已下载部分，自动切换下一节点续传，最后校验大小、扩展名和可选 SHA256。

    安全红线：不向任何加速镜像发送 GitHub 账号密码、Cookie、Token 或自定义鉴权头；
    只接受公开 GitHub 文件 URL，且拒绝 URL 内嵌凭据。

.EXAMPLE
    .\auto_route_download.ps1 -Url "https://github.com/AdePavel/SingleLanguageBypass/releases/download/v2.0/SingleLanguageBypass.exe"

.EXAMPLE
    .\auto_route_download.ps1 -Url "<url>" -OutDir "D:\Downloads" -FileName "tool.exe" -Sha256 "<64位十六进制>" -Json
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)][string]$Url,
    [string]$OutDir = 'D:\Downloads',
    [string]$FileName = '',
    [string]$Sha256 = '',
    [string]$MirrorsFile = '',
    [ValidateSet('auto', 'curl', 'aria2c')][string]$Engine = 'auto',
    [int]$ProbeTimeout = 5,
    [int]$StallSeconds = 20,
    [int]$MaxMinutes = 120,
    [switch]$Json
)

if (-not $MirrorsFile) { $MirrorsFile = Join-Path (Split-Path -Parent $PSScriptRoot) 'mirrors.json' }
$ErrorActionPreference = 'Stop'
[Console]::OutputEncoding = [Text.Encoding]::UTF8

function Write-Log([string]$msg) {
    if (-not $Json) { Write-Host "[ghfast] $msg" }
}

function Get-Prop([object]$obj, [string]$name, $default) {
    if ($null -eq $obj) { return $default }
    $p = $obj.PSObject.Properties[$name]
    if ($null -eq $p -or $null -eq $p.Value) { return $default }
    return $p.Value
}

# ---------- 1. 校验原始 GitHub URL ----------
$orig = $Url.Trim()
if ($orig -notmatch '^https://') { throw "只接受 https:// 开头的 GitHub URL：$orig" }
$uri = [Uri]$orig
$allowedHosts = @('github.com', 'www.github.com', 'objects.githubusercontent.com', 'raw.githubusercontent.com', 'release-assets.githubusercontent.com')
if ($allowedHosts -notcontains $uri.Host.ToLowerInvariant()) {
    throw "不是 GitHub 文件域名（$($uri.Host)），出于安全红线拒绝处理：$orig"
}
if ($uri.UserInfo -or $orig -match '(?i)(token|access_token|password|pwd|secret|auth)=') {
    throw 'URL 含凭据或认证参数，拒绝发送给第三方加速镜像。'
}
if ($orig -match '[\r\n]') { throw 'URL 含非法换行字符。' }

$urlFileName = [Uri]::UnescapeDataString(($uri.AbsolutePath -split '/')[-1])
if ([string]::IsNullOrWhiteSpace($urlFileName) -or $urlFileName -eq 'download') {
    throw "无法从 URL 推断文件名，请用 -FileName 显式指定：$orig"
}
if ($urlFileName -match '[\\/:*?"<>|]') { throw "推断出的文件名含非法字符：$urlFileName" }
$targetName = if ($FileName) { $FileName.Trim() } else { $urlFileName }
if ($targetName -match '[\\/:*?"<>|]') { throw "目标文件名含非法字符：$targetName" }
if (-not $Json) {
    $origExt = [IO.Path]::GetExtension($urlFileName)
    $destExt = [IO.Path]::GetExtension($targetName)
    if ($origExt -and $destExt -and $origExt -ne $destExt) {
        Write-Log "警告：原文件扩展名 $origExt 与目标文件名扩展名 $destExt 不一致"
    }
}

# ---------- 2. 读取配置 ----------
if (-not (Test-Path -LiteralPath $MirrorsFile)) { throw "找不到 mirrors.json：$MirrorsFile" }
$cfg = Get-Content -LiteralPath $MirrorsFile -Raw -Encoding UTF8 | ConvertFrom-Json
$settings = Get-Prop $cfg 'settings' @{}
$probeTimeout = [int](Get-Prop $settings 'probe_timeout_seconds' $ProbeTimeout)
if ($ProbeTimeout -ne 5) { $probeTimeout = $ProbeTimeout }
$probeBytes = [int](Get-Prop $settings 'probe_range_bytes' 65536)
$connectTimeout = [int](Get-Prop $settings 'connect_timeout_seconds' 10)
$stallSeconds = [int](Get-Prop $settings 'stall_seconds' $StallSeconds)
$maxMinutes = [int](Get-Prop $settings 'max_total_minutes' $MaxMinutes)
$allowDirect = [bool](Get-Prop $settings 'allow_direct_fallback' $false)

$mirrors = @()
foreach ($m in @($cfg.mirrors)) {
    if (-not (Get-Prop $m 'enabled' $true)) { continue }
    $prefix = [string](Get-Prop $m 'prefix' '')
    if ($prefix -and $prefix.StartsWith('https://')) {
        if (-not $prefix.EndsWith('/')) { $prefix += '/' }
        $mirrors += [pscustomobject]@{ Name = [string](Get-Prop $m 'name' $prefix); Prefix = $prefix }
    }
}
if ($mirrors.Count -eq 0) { throw 'mirrors.json 中没有启用的 https 加速前缀。' }

$curlCmd = (Get-Command curl.exe -ErrorAction SilentlyContinue).Source
if (-not $curlCmd) { throw '找不到 Windows 自带 curl.exe。' }
$aria2Cmd = (Get-Command aria2c -ErrorAction SilentlyContinue).Source
if ($Engine -eq 'aria2c' -and -not $aria2Cmd) { throw '指定了 -Engine aria2c 但未安装 aria2c。' }
$useAria2 = ($Engine -eq 'aria2c') -or ($Engine -eq 'auto' -and $aria2Cmd)

if (-not (Test-Path -LiteralPath $OutDir)) {
    New-Item -ItemType Directory -Path $OutDir -Force | Out-Null
}
$target = Join-Path $OutDir $targetName
$tmpDir = Join-Path $env:TEMP ("ghfast_" + [guid]::NewGuid().ToString('N').Substring(0, 8))
New-Item -ItemType Directory -Path $tmpDir -Force | Out-Null

# ---------- 3. 短请求探测所有节点 ----------
function Invoke-CurlProbe([string]$testUrl, [string]$mode) {
    $outFile = Join-Path $tmpDir ([guid]::NewGuid().ToString('N'))
    $args = @('-s', '-L', '--max-time', "$probeTimeout", '--connect-timeout', "$probeTimeout",
              '-o', $outFile, '-D', ($outFile + '.hdr'), '-w', '%{http_code}|%{time_total}|%{size_download}|%{speed_download}',
              $testUrl)
    if ($mode -eq 'HEAD') { $args += '-I' }
    else { $args += @('-r', "0-$($probeBytes - 1)") }
    $raw = & $curlCmd @args 2>$null
    $code = 0; $elapsed = 99.0; $bytes = 0; $speed = 0.0
    $parts = ("$raw" -split '\|')
    if ($parts.Count -ge 4) {
        [void][int]::TryParse($parts[0], [ref]$code)
        [void][double]::TryParse($parts[1], [ref]$elapsed)
        [void][int]::TryParse($parts[2], [ref]$bytes)
        [void][double]::TryParse($parts[3], [ref]$speed)
    }
    $expectedSize = 0
    $hdrFile = $outFile + '.hdr'
    if (Test-Path -LiteralPath $hdrFile) {
        $hdrText = [string](Get-Content -LiteralPath $hdrFile -Raw -Encoding UTF8)
        if ($null -eq $hdrText) { $hdrText = '' }
        $m = [regex]::Match($hdrText, '(?i)Content-Range:\s*bytes\s+\d+-\d+/(\d+)')
        if ($m.Success) { [void][int64]::TryParse($m.Groups[1].Value, [ref]$expectedSize) }
        elseif ($mode -eq 'HEAD') {
            $m2 = [regex]::Match($hdrText, '(?i)Content-Length:\s*(\d+)')
            if ($m2.Success) { [void][int64]::TryParse($m2.Groups[1].Value, [ref]$expectedSize) }
        }
    }
    Remove-Item -LiteralPath $outFile, $hdrFile -Force -ErrorAction SilentlyContinue
    return [pscustomobject]@{
        Code = $code; Elapsed = $elapsed; Bytes = $bytes; Speed = $speed
        ExpectedSize = $expectedSize; Ok = ($code -eq 200 -or $code -eq 206) -and ($mode -eq 'HEAD' -or $bytes -gt 0)
    }
}

Write-Log "探测 $($mirrors.Count) 个加速节点（HEAD 优先，失败或需测速则用 Range 0-$($probeBytes - 1) 小请求，超时 ${probeTimeout}s）..."
$probes = @()
foreach ($m in $mirrors) {
    $accUrl = $m.Prefix + $orig
    $head = Invoke-CurlProbe $accUrl 'HEAD'
    $range = $null
    if ($head.Ok -or $head.Code -eq 0) {
        $range = Invoke-CurlProbe $accUrl 'RANGE'
    }
    $ok = ($range -and $range.Ok) -or $head.Ok
    $speed = if ($range -and $range.Ok -and $range.Speed -gt 0) { $range.Speed } elseif ($head.Ok -and $head.Elapsed -gt 0) { ($probeBytes / $head.Elapsed) } else { 0 }
    $elapsed = if ($range -and $range.Ok) { $range.Elapsed } else { $head.Elapsed }
    $expected = if ($range -and $range.ExpectedSize -gt 0) { $range.ExpectedSize } else { $head.ExpectedSize }
    $probes += [pscustomobject]@{
        Name = $m.Name; Prefix = $m.Prefix; Url = $accUrl
        Ok = $ok; HeadCode = $head.Code; RangeCode = $(if ($range) { $range.Code } else { 0 })
        Elapsed = [math]::Round($elapsed, 2); Speed = [math]::Round($speed, 0)
        ExpectedSize = $expected
    }
    $desc = if ($ok) { "可用 $([math]::Round($speed/1024,1)) KB/s ($elapsed s)" } else { "不可用 HEAD=$($head.Code) RANGE=$(if ($range) { $range.Code } else { 'skip' })" }
    Write-Log ("  {0,-28} {1}" -f $m.Name, $desc)
}

$expectedSize = ($probes | Where-Object { $_.ExpectedSize -gt 0 } | Select-Object -First 1).ExpectedSize
# 先按探测速度排序，再把未探测成功的按配置顺序附后
$candidates = @($probes | Where-Object { $_.Ok } | Sort-Object -Property Speed -Descending)
$candidates += @($probes | Where-Object { -not $_.Ok })
if ($allowDirect) {
    $candidates += [pscustomobject]@{ Name = 'direct'; Prefix = ''; Url = $orig; Ok = $false; Speed = 0; ExpectedSize = 0 }
}
if (-not ($candidates | Where-Object { $_.Ok })) {
    Write-Log '全部节点探测失败，按 mirrors.json 配置顺序轮询。'
}

# ---------- 4. 断点续传下载 + 失败/停滞自动切换 ----------
$watch = [Diagnostics.Stopwatch]::StartNew()
$attempts = @()
$success = $false
$usedNode = ''
$lastError = ''
$deadline = $maxMinutes * 60

foreach ($cand in $candidates) {
    if ($watch.Elapsed.TotalSeconds -ge $deadline) { $lastError = '超过最大总耗时'; break }
    $resume = ($expectedSize -gt 0) -and (Test-Path -LiteralPath $target) -and ((Get-Item -LiteralPath $target).Length -lt $expectedSize)
    if ($expectedSize -gt 0 -and (Test-Path -LiteralPath $target) -and ((Get-Item -LiteralPath $target).Length -ge $expectedSize)) {
        $success = $true; $usedNode = $cand.Name; break
    }
    Write-Log ("使用节点 {0}（{1}），{2}" -f $cand.Name, $(if ($cand.Ok) { '探测通过' } else { '顺序轮询' }), $(if ($resume) { '断点续传' } else { '开始下载' }))

    $chunkAttempts = 0
    while ($watch.Elapsed.TotalSeconds -lt $deadline -and $chunkAttempts -lt 30) {
        $chunkAttempts++
        $before = if (Test-Path -LiteralPath $target) { (Get-Item -LiteralPath $target).Length } else { 0 }
        $chunkMax = [math]::Min(90, [math]::Max(15, $deadline - [int]$watch.Elapsed.TotalSeconds))

        if ($useAria2) {
            $aArgs = @('-x', '16', '-s', '16', '-k', '1M', '-c', '--retry-wait=2', '-m', '5',
                       "--connect-timeout=$connectTimeout", "--timeout=$stallSeconds",
                       "--max-time=$chunkMax", '-d', $OutDir, '-o', $targetName, $cand.Url)
            $prevEap = $ErrorActionPreference; $ErrorActionPreference = 'Continue'
            try { & $aria2Cmd @aArgs 2>&1 | Out-Null } finally { $ErrorActionPreference = $prevEap }
            $exitCode = $LASTEXITCODE
            $chunkCode = if ($exitCode -eq 0) { 200 } else { 0 }
        } else {
            $cArgs = @('-L', '-C', '-', '--retry', '2', '--retry-delay', '2',
                       '--connect-timeout', "$connectTimeout", '--max-time', "$chunkMax",
                       '--compressed',
                       '-o', $target, '-w',
                       '%{http_code}|%{size_download}|%{speed_download}|%{time_total}')
            $cArgs += $cand.Url
            # PowerShell 5.1 在 ErrorActionPreference=Stop 下会把 curl 进度 stderr 当 NativeCommandError 抛出
            $prevEap = $ErrorActionPreference; $ErrorActionPreference = 'Continue'
            try { $chunkRaw = & $curlCmd @cArgs 2>&1 | Out-String } finally { $ErrorActionPreference = $prevEap }
            $exitCode = $LASTEXITCODE
            $chunkCode = 0
            $p = ("$chunkRaw" -split '\|')
            if ($p.Count -ge 1) { [void][int]::TryParse($p[0].Trim(), [ref]$chunkCode) }
        }

        $after = if (Test-Path -LiteralPath $target) { (Get-Item -LiteralPath $target).Length } else { 0 }
        $grew = $after - $before
        $attempts += [pscustomobject]@{ Node = $cand.Name; Chunk = $chunkAttempts; HttpCode = $chunkCode; Exit = $exitCode; Before = $before; After = $after; Grew = $grew }

        if ($expectedSize -gt 0 -and $after -ge $expectedSize) { $success = $true; $usedNode = $cand.Name; break }
        if ($exitCode -eq 0 -and ($chunkCode -eq 200 -or $chunkCode -eq 206) -and $grew -le 0 -and $expectedSize -eq 0) {
            $success = $true; $usedNode = $cand.Name; break
        }
        # 416 = 请求范围超出（通常已下完，但没有预期大小），校验后结束
        if ($chunkCode -eq 416 -and $after -gt 0) { $success = $true; $usedNode = $cand.Name; break }
        # 无进展或出错：切换节点，保留已下载部分
        if ($grew -le 0 -or ($exitCode -ne 0 -and $chunkCode -notin @(200, 206))) {
            $lastError = "节点 $($cand.Name) 无新增字节或退出码 $exitCode (HTTP $chunkCode)"
            Write-Log "  $lastError，切换到下一节点继续续传"
            break
        }
        Write-Log ("  进度 {0:N0} / {1} bytes（本轮 +{2:N0}）" -f $after, $(if ($expectedSize -gt 0) { $expectedSize } else { '?' }), $grew)
    }
    if ($success) { break }
}
$watch.Stop()

# ---------- 5. 校验 ----------
$fileInfo = if (Test-Path -LiteralPath $target) { Get-Item -LiteralPath $target } else { $null }
$sizeOk = [bool]($fileInfo -and $fileInfo.Length -gt 0)
if ($sizeOk -and $expectedSize -gt 0) { $sizeOk = ($fileInfo.Length -eq $expectedSize) }
$extOk = $true
if ($fileInfo -and $urlFileName -match '\.[A-Za-z0-9]+$') {
    $extOk = ([IO.Path]::GetExtension($fileInfo.Name) -ieq [IO.Path]::GetExtension($urlFileName))
}
$shaActual = if ($sizeOk) { (Get-FileHash -LiteralPath $target -Algorithm SHA256).Hash.ToLowerInvariant() } else { '' }
$shaOk = $true
if ($Sha256) { $shaOk = ($shaActual -eq $Sha256.Trim().ToLowerInvariant()) }

$finalOk = $success -and $sizeOk -and $extOk -and $shaOk
$report = [ordered]@{
    ok = $finalOk
    url = $orig
    output = $target
    node = $usedNode
    size_bytes = $(if ($fileInfo) { $fileInfo.Length } else { 0 })
    expected_size_bytes = $expectedSize
    size_match = $sizeOk
    extension_match = $extOk
    sha256 = $shaActual
    sha256_expected = $(if ($Sha256) { $Sha256.Trim().ToLowerInvariant() } else { $null })
    sha256_match = $shaOk
    elapsed_seconds = [math]::Round($watch.Elapsed.TotalSeconds, 2)
    avg_speed_kbps = $(if ($fileInfo -and $watch.Elapsed.TotalSeconds -gt 0) { [math]::Round(($fileInfo.Length / $watch.Elapsed.TotalSeconds) / 1024, 1) } else { 0 })
    engine = $(if ($useAria2) { 'aria2c' } else { 'curl' })
    probes = @($probes | ForEach-Object {
        [ordered]@{ name = $_.Name; ok = $_.Ok; head = $_.HeadCode; range = $_.RangeCode; elapsed_s = $_.Elapsed; speed_bps = $_.Speed }
    })
    switches = @($attempts | Where-Object { $_.Chunk -eq 1 } | ForEach-Object { $_.Node })
    error = $(if (-not $finalOk) { $lastError } else { $null })
}

Remove-Item -LiteralPath $tmpDir -Recurse -Force -ErrorAction SilentlyContinue

if ($Json) {
    $report | ConvertTo-Json -Depth 8
} else {
    Write-Log ("结果：{0} | 节点 {1} | 大小 {2:N0} bytes（期望 {3}）| 耗时 {4}s | 均速 {5} KB/s" -f `
        $(if ($finalOk) { '成功' } else { '失败' }), $usedNode, $report.size_bytes, $(if ($expectedSize -gt 0) { $expectedSize } else { '未知' }), $report.elapsed_seconds, $report.avg_speed_kbps)
    Write-Log "路径：$target"
    Write-Log "大小校验：$($sizeOk) | 扩展名校验：$($extOk) | SHA256：$($shaActual)（校验=$($shaOk)）"
    if (-not $finalOk -and $lastError) { Write-Log "错误：$lastError" }
}
if (-not $finalOk) { exit 1 }
