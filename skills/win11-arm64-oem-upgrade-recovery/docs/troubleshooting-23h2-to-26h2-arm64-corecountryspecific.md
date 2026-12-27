# 排查手册：Windows 11 ARM64 23H2 → 26H2 就地升级与 CoreCountrySpecific 激活失败

> 适用对象：**自带正版 OEM / 数字许可证**的 Windows 11 ARM64 设备（如华为 MateBook E Go）。
> 本手册只做故障排查、就地升级与 SKU 错配恢复，**不提供任何破解、KMS、第三方激活码或绕过盗版检测的内容**。
> 操作前请先备份重要数据与注册表；不同品牌/机型/ISO 可能有差异；**优先使用官方 Windows Update 与品牌恢复镜像**。

## 一、症状与背景

| 现象 | 说明 |
| --- | --- |
| Windows 11 23H2 停止更新 | 系统版本过旧，收不到后续累积更新 |
| 更新被暂停到 2027 | 设置里“暂停更新”被拉到很晚，或更新服务异常 |
| 更新卡在 8% | 更新组件、磁盘空间或 SKU 问题 |
| 报“更新服务正在关闭” | Windows Update 服务在安装过程中被中断或异常 |
| 用官方通用 ARM64 ISO 就地升级后变 SKU | 原版 **CoreCountrySpecific（OEM_DM，家庭中文版）** 变成 **CoreSingleLanguage** 或 **Core** |
| 激活失败 | 报 `0xC004C003` / `0xC004F034` / `0xC004F069`，提示找不到有效数字许可证 |

根因：**通用 ARM64 ISO 里通常没有 `CoreCountrySpecific` 这个 SKU**，只有 `Core` / `CoreSingleLanguage` / `Professional`。
就地升级后系统被套到通用 SKU 上，与主板原厂 OEM 授权（OEM_DM）对不上，于是激活失败。

## 二、关键排查顺序（先只读，再动手）

1. **只读检查**（正在安装时绝对不要停服务、删缓存、杀进程）：
   - 版本：`winver`
   - `EditionID` / `ProductName`：`HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion`
   - 激活状态：`slmgr /dlv`、`slmgr /xpr`
   - 更新服务状态与更新历史
   - 是否有 `SetupHost.exe` 或 `$WINDOWS.~BT` 正在安装
   - 可直接运行本技能自带只读脚本：`scripts/check_system_state.ps1`、`scripts/check_activation.ps1`
2. **清理磁盘**：设置 → 存储 → 清理建议，删除“以前的 Windows 安装文件”（约 18.9GB）等，恢复 C 盘空间。
3. **确认 ISO**：
   - 必须是 **ARM64 对应语言** 的官方 ISO，不能用 x64。
   - 优先 Windows Update；MateBook E Go 不走普通 x64 安装助手。
4. **就地升级**：
   - 若“保留个人文件和应用”变灰，说明 `EditionID` 与目标映像 SKU 不一致。
   - 先备份注册表（`scripts/backup_registry.ps1`），再临时改：
     - `HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion` 的 `EditionID = CoreSingleLanguage`
     - `ProductName = Windows 11 Home China`
   - 安装时选“保留个人文件和应用”，不勾“帮助改进安装”，选“不是现在”下载更新。

## 三、踩坑记录

- 在 **CMD** 里直接跑 PowerShell 语法会报错。
- `wmic` 已被移除，改用 `Get-CimInstance`。
- `slmgr /ipk` 跨 SKU 会报 `0xC004F069`，不要硬来。
- `DISM /Get-TargetEditions` 没有 `CoreCountrySpecific`，属正常。

## 四、升级后的激活恢复（SKU 错配恢复）

1. **不要找网上 key、不要用 KMS、不要用第三方激活码。**
2. 先用主板原装 25 位 OEM 密钥确认授权还在：
   ```powershell
   powershell -Command "(Get-CimInstance -ClassName SoftwareLicensingService -Property OA3xOriginalProductKey).OA3xOriginalProductKey"
   ```
3. 使用开源工具 **SingleLanguageBypass（AdePavel）** 的**第 1 步 CHANGE KEY**：
   - 按提示把 UAC 临时拉到“从不通知”，确定后手动重启。
   - 重启后转为标准 **Windows 11 家庭版 Core**，读取微软账户数字许可证，恢复已激活 / 永久激活。
   - **不要继续点第 2 / 3 / 4 步**，成功后关闭工具。
4. 收尾：
   - 恢复 UAC 默认（倒数第二档）。
   - 验证：`winver`、`slmgr /dlv`、`slmgr /xpr`。
   - 清理 `.crdownload` 残留。
   - ISO 和工具留几天再删。

## 五、错误码对照

| 错误码 | 常见含义 | 处理方向 |
| --- | --- | --- |
| `0xC004C003` | 找不到有效许可证 | 确认主板 OEM 密钥 / 数字许可证，按本手册恢复 SKU |
| `0xC004F034` | 许可证无效或无法激活 | 检查 EditionID 与许可证是否匹配 |
| `0xC004F069` | 跨 SKU 安装密钥失败 | 不要强行 `slmgr /ipk`，走 SKU 恢复流程 |

## 六、安全红线

- 禁止不明来源的 KMS / 激活脚本。
- 禁止向第三方镜像发送 GitHub 密码 / Cookie / Token。
- 改注册表 / 服务 / 缓存前先导出备份。
- 安装更新时禁止打断。
- 提醒保留原厂恢复镜像 / 华为电脑管家驱动。

> 本文是经验整理，不构成任何授权或法律保证。请始终以微软官方与设备厂商文档为准。
