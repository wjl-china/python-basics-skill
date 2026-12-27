# Windows 11 ARM64 OEM 跨版本升级与激活修复

面向自带正版 OEM / 数字许可证的 Windows 11 ARM64 设备（如华为 MateBook E Go）的故障排查手册与 DSH 技能包。

## 适用人群

- Windows 11 23H2 等旧版本停更、更新被暂停到 2027、更新卡在 8%、提示“更新服务正在关闭”的 ARM64 设备用户。
- OEM 原版为 Windows 11 家庭中文版 **CoreCountrySpecific（OEM_DM）**，用通用 ARM64 ISO 就地升级后变成 CoreSingleLanguage 或 Core、激活报 `0xC004C003` / `0xC004F034` / `0xC004F069` 的用户。

## 免责声明

- 本手册仅用于**自带正版 OEM / 数字许可证**设备的故障排查、就地升级与 SKU 错配恢复，帮助保住数据与正版授权。
- 不提供、不内置任何破解工具、KMS 地址、第三方激活码或绕过盗版检测的内容。
- **操作前先备份数据与注册表**；不同品牌/机型/ISO 可能存在差异；**优先使用官方 Windows Update 与品牌恢复镜像**。

## 快速流程

1. 只读检查系统状态（`scripts/check_system_state.ps1`）与激活状态（`scripts/check_activation.ps1`）；若 `SetupHost` / `$WINDOWS.~BT` 正在运行，**等待完成，不要打断**。
2. 清理磁盘（删除“以前的 Windows 安装文件”等，释放约 18.9GB）。
3. 准备官方 **ARM64 对应语言** ISO；优先 Windows Update。
4. 备份注册表（`scripts/backup_registry.ps1`）；如“保留个人文件和应用”变灰，按需临时调整 `EditionID` / `ProductName`。
5. 就地升级，选择“保留个人文件和应用”。
6. 升级后若激活失败，按 `docs/troubleshooting-23h2-to-26h2-arm64-corecountryspecific.md` 的步骤用正版 OEM 授权恢复。
7. 收尾：恢复 UAC、验证 `winver` / `slmgr /dlv` / `slmgr /xpr`、清理残留。

## 常见错误码对照表

| 错误码 | 常见含义 | 处理方向 |
| --- | --- | --- |
| `0xC004C003` | 找不到有效许可证 | 确认主板 OEM 密钥 / 数字许可证，按文档恢复 SKU |
| `0xC004F034` | 许可证无效或无法激活 | 检查 EditionID 与许可证是否匹配 |
| `0xC004F069` | 跨 SKU 安装密钥失败 | 不要强行 `slmgr /ipk`，走 SKU 恢复流程 |
| 更新卡 8% / “更新服务正在关闭” | 更新组件或 SKU 问题 | 只读检查更新服务与日志，先清磁盘，再用官方 ISO |

## 如何下载 SingleLanguageBypass

- 从开源作者 **AdePavel** 的 SingleLanguageBypass 官方仓库下载（自行核对来源与校验和）。
- 本仓库**不内置**该工具，也不提供任何激活码 / KMS。

## 如何校验文件

- 下载后核对发布页提供的 SHA256（`Get-FileHash <文件> -Algorithm SHA256`），确认来源可信后再运行。

## 如何恢复 UAC

- 运行工具时若临时把 UAC 拉到“从不通知”，完成后务必把 UAC 调回默认（倒数第二档），然后重启。

## 如何反馈

- 在 GitHub 仓库开 Issue，附上系统版本、`EditionID`、错误码与已做步骤（**不要贴出任何密钥、序列号或个人信息**）。

## 技能结构

```
skills/win11-arm64-oem-upgrade-recovery/
├── SKILL.md
├── README.md
├── checklists/
│   └── pre-upgrade-checklist.md
├── scripts/
│   ├── check_system_state.ps1
│   ├── check_activation.ps1
│   └── backup_registry.ps1
└── docs/
    └── troubleshooting-23h2-to-26h2-arm64-corecountryspecific.md
```
