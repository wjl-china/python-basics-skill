# 升级前检查清单（Windows 11 ARM64 OEM）

- [ ] 已备份重要数据（个人文件、驱动、注册表）。
- [ ] 已确认设备为 ARM64，且为自带正版 OEM / 数字许可证。
- [ ] 已确认当前版本、`EditionID`、`ProductName`、激活状态。
- [ ] 已确认没有 `SetupHost` / `$WINDOWS.~BT` 正在安装（正在安装时**绝不打断**）。
- [ ] 已清理磁盘，释放“以前的 Windows 安装文件”等空间（约 18.9GB）。
- [ ] 已准备官方 **ARM64 对应语言** 的 ISO（非 x64）。
- [ ] 已优先尝试 Windows Update。
- [ ] 已备份注册表（`scripts/backup_registry.ps1`）。
- [ ] 已知晓：通用 ISO 通常没有 CoreCountrySpecific，只有 Core / CoreSingleLanguage / Professional。
- [ ] 已知晓：若“保留个人文件和应用”变灰，需按文档临时调整 `EditionID` / `ProductName`。
- [ ] 已保留原厂恢复镜像 / 品牌电脑管家驱动。
- [ ] 已记住收尾步骤：恢复 UAC、`winver`、`slmgr /dlv`、`slmgr /xpr`、清理残留。
