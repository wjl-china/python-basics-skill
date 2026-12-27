---
name: win11-arm64-oem-upgrade-recovery
description: 排查并修复“自带正版 OEM/数字许可证”的 Windows 11 ARM64 设备跨版本升级（如 23H2 → 26H2）卡住、更新被暂停、以及就地升级后 SKU 错配导致的 0xC004C003 / 0xC004F034 / 0xC004F069 激活失败问题。只做故障排查、就地升级和 SKU 错配恢复，不提供任何破解、KMS、盗版激活手段。
---

# Windows 11 ARM64 OEM 跨版本升级与激活修复

> **定位与免责声明**
> - 仅适用于**自带正版 OEM/数字许可证**的设备：用于故障排查、就地升级、SKU 错配恢复，帮助用户保住数据与正版授权。
> - **禁止**用作破解工具，**禁止**内置或提供任何第三方激活码、KMS 地址、绕过盗版检测的内容。
> - 操作前先备份；不同品牌/机型/ISO 可能存在差异；**优先使用官方 Windows Update 与品牌恢复镜像**。

## 1. 触发场景

- 华为 MateBook E Go 等 ARM64 设备，Windows 11 23H2 停更、更新被暂停到 2027、更新卡在 8%、报“更新服务正在关闭”。
- OEM 原版是 **Windows 11 家庭中文版 CoreCountrySpecific（OEM_DM）**。
- 用官方通用 ARM64 ISO 就地升级后，系统变成 **CoreSingleLanguage 或 Core**，激活报：
  - `0xC004C003`
  - `0xC004F034`
  - `0xC004F069`
  - 提示找不到有效数字许可证。

## 2. 关键排查顺序

1. **先只读检查**：版本、`EditionID`、激活状态、服务状态、更新历史、是否存在 `SetupHost` / `$WINDOWS.~BT` 正在安装。
   - **正在安装更新时，绝对不要停服务、删缓存、杀进程。**
   - 可用本技能自带只读脚本：`scripts/check_system_state.ps1`、`scripts/check_activation.ps1`。
2. **清理磁盘**：设置 → 存储 → 清理建议，删除“以前的 Windows 安装文件”（约 18.9GB）等，恢复 C 盘空间。
3. **确认 ISO**：
   - 必须是 **ARM64 对应语言** 的官方 ISO，不能用 x64。
   - 优先 Windows Update；MateBook E Go 不走普通 x64 安装助手。
   - 通用 ISO 里通常没有 `CoreCountrySpecific`，只有 `Core` / `CoreSingleLanguage` / `Professional`。
4. **就地升级**：
   - 如果“保留个人文件和应用”变灰，说明 `EditionID` 与目标映像 SKU 不一致。
   - 先备份注册表（`scripts/backup_registry.ps1`），再临时改：
     - `HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion` 的 `EditionID = CoreSingleLanguage`
     - `ProductName = Windows 11 Home China`
   - 安装时选“保留个人文件和应用”，不勾“帮助改进安装”，选“不是现在”下载更新。
5. **升级后的激活恢复**：
   - 升级成 `CoreSingleLanguage` 后**不要找网上 key、不要用 KMS**。
   - 用主板原装 25 位 OEM 密钥查询确认授权还在：
     ```powershell
     powershell -Command "(Get-CimInstance -ClassName SoftwareLicensingService -Property OA3xOriginalProductKey).OA3xOriginalProductKey"
     ```
6. **踩坑记录**：
   - 在 CMD 里直接跑 PowerShell 语法会报错。
   - `wmic` 已被移除。
   - `slmgr /ipk` 跨 SKU 会报 `0xC004F069`。
   - `DISM /Get-TargetEditions` 没有 `CoreCountrySpecific`。
7. **修复路径（SKU 错配恢复）**：
   - 使用开源工具 **SingleLanguageBypass（AdePavel）** 的**第 1 步 CHANGE KEY**。
   - 按提示把 UAC 临时拉到“从不通知”，确定后手动重启。
   - 重启后转为标准 **Windows 11 家庭版 Core**，读取微软账户数字许可证，恢复已激活/永久激活。
   - **不要继续点 2 / 3 / 4 步**，成功后关闭工具。
8. **收尾**：
   - 恢复 UAC 默认（倒数第二档）。
   - 验证：`winver`、`slmgr /dlv`、`slmgr /xpr`。
   - 清理 `.crdownload` 残留。
   - ISO 和工具留几天再删。

## 3. 安全红线

- 禁止不明来源 KMS / 激活脚本。
- 禁止向第三方镜像发送 GitHub 密码 / Cookie / Token。
- 改注册表 / 服务 / 缓存前先导出备份。
- 安装更新时禁止打断。
- 提醒保留原厂恢复镜像 / 华为电脑管家驱动。

## 4. 工具脚本

| 脚本 | 作用 | 是否只读 |
| --- | --- | --- |
| `scripts/check_system_state.ps1` | 输出 winver 版本、EditionID、ProductName、CPU 架构、内存、C 盘剩余、`$WINDOWS.~BT` 是否存在 | 只读 |
| `scripts/check_activation.ps1` | 输出许可证状态（`slmgr /dlv` 关键字段 / Get-CimInstance） | 只读 |
| `scripts/backup_registry.ps1` | 导出 CurrentVersion、WindowsUpdate 相关注册表到指定目录 | 只读导出 |

全部脚本：只读优先、中文输出、不自动提权、不自动改注册表/激活。
