---
name: github-fast-download
description: Automatically probe GitHub acceleration mirrors, pick the fastest reachable node, and download Release or raw GitHub files with resume and verification. Use when downloading GitHub release assets, installers, or raw files that are slow or blocked; user provides the original GitHub URL and an optional save directory (default D:\\Downloads).
---

# GitHub 加速下载 Skill

把多个可用的 GitHub 加速前缀封装成一个自动路由下载器：给一个原始 GitHub 文件 URL，自动短探测选最快节点、断点续传下载、失败切节点、最后校验大小/扩展名/可选 SHA256。

## 何时使用

- 下载 GitHub Release 附件、安装包、raw 文件慢或连不上
- 用户给出 `https://github.com/.../releases/download/...` 或 `https://raw.githubusercontent.com/...` 链接并要求保存

## 文件结构

```
github-fast-download/
├── SKILL.md                        # 本说明
├── mirrors.json                    # 加速前缀池与探测参数（可手动增删节点）
└── scripts/
    └── auto_route_download.ps1     # 自动路由下载器（Windows PowerShell 5.1+，无需管理员权限）
```

## 用法

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File "scripts/auto_route_download.ps1" `
  -Url "https://github.com/owner/repo/releases/download/v1.0/tool.exe"
```

常用参数：

| 参数 | 说明 | 默认 |
| --- | --- | --- |
| `-Url` | 原始 GitHub 文件 URL（必填，仅 https） | — |
| `-OutDir` | 保存目录 | `D:\\Downloads` |
| `-FileName` | 自定义保存文件名 | 从 URL 推断 |
| `-Sha256` | 期望的 SHA256（64 位十六进制），提供则比对 | 空 |
| `-MirrorsFile` | 自定义 mirrors.json 路径 | 同级目录 `mirrors.json` |
| `-Engine` | `auto` / `curl` / `aria2c` | `auto` |
| `-ProbeTimeout` | 单节点探测超时秒数 | 5 |
| `-StallSeconds` | 停滞判定秒数 | 20 |
| `-MaxMinutes` | 总耗时上限分钟 | 120 |
| `-Json` | 只输出 JSON 报告 | 关 |

## 工作流程

1. **URL 校验**：只接受 `github.com` / `www.github.com` / `objects.githubusercontent.com` / `raw.githubusercontent.com` / `release-assets.githubusercontent.com` 的 https URL；拒绝 URL 内嵌凭据或 `token=`/`password=` 等认证参数，不向任何镜像发送账号密码、Cookie、Token。
2. **短探测**：对每个启用节点先 HEAD，再 `Range: bytes=0-65535` 小范围 GET（超时 5 秒）；返回 200/206 且耗时最短、速度最快的节点优先。全部失败时按 `mirrors.json` 顺序轮询。
3. **断点续传**：优先 Windows 自带 `curl.exe -L -C - --retry 2 --retry-delay 2 --connect-timeout 10`；检测到 `aria2c` 可用 `-x 16 -s 16 -k 1M -c` 多线程。节点失败或停滞保留已下载部分，自动切下一节点续传，不从头重下。
4. **校验与报告**：校验文件大小（与 `Content-Length`/`Content-Range` 比对）、扩展名、可选 SHA256；输出原始 URL、最终节点、耗时、均速、保存路径、大小、校验结果；加 `-Json` 得结构化报告。

## 节点池

默认 5 个节点写在 `mirrors.json`，按名称、前缀、`enabled` 配置；以后只需改这个文件即可增删节点或调整顺序，不用改脚本逻辑：

- `https://ghfast.top/`
- `https://ghproxy.net/`
- `https://gh-proxy.com/`
- `https://ghproxy.cc/`
- `https://mirror.ghproxy.com/`

## 安全边界

- 仅处理公开 GitHub 文件 URL，绝不写 GitHub 密码、Cookie、Token 进仓库或发给镜像。
- 默认保存到 `D:\\Downloads`，不占 C 盘；下载不需要管理员权限。
