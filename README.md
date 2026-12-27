# Python 编程入门宝典（python-basics-skill）

一个 DeepSeek Harness (DSH) 的技能插件：给 AI 一套「如何当 Python 老师」的指令。

作者：武建良　许可证：MIT

## 这是什么

它不是给人自学的电子书，而是**给 AI 代理执行的教学指令**。装进 DSH 后：

- AI 遇到 Python 入门问题会自动加载（也可点名使用）
- 先判断学习者基础，一次只讲一个概念
- 每个概念按固定节奏讲：一句话定位 → 最小可运行示例 → 逐行拆解 → 常见坑 → 小练习（先思路后答案）
- 覆盖 7 个模块、17 个常见入门问题，全部配可运行示例

## 安装

在 DSH 里：

```
dsh plugin add python-basics-skill
```

安装后技能出现在技能中心。之后直接问 Python 问题即可，例如「我要学 Python」「写个判断回文的函数」「列表和字典有什么区别」。

## 覆盖内容

1. Python 编程简介
2. 环境搭建与配置
3. 基本数据类型和操作
4. 控制流（循环、条件、异常处理）
5. 函数和模块
6. 图形用户界面（Tkinter）
7. 示例项目和练习（计算器、回文、斐波那契、CSV、文件读写、OOP、猜数字、收件箱等）

## 目录结构

```
python-basics-skill/
├── package.json          # npm + dsh.bundle 清单
├── cordis.patch.yml      # 注册 skill-filesystem 提供器
├── lib/index.js          # 解析打包后的技能根目录
├── LICENSE               # MIT
├── README.md             # 本说明
└── skills/python-basics/ # 技能本体
    ├── SKILL.md
    ├── references/       # 7 个模块讲义 + 提示词映射表
    └── examples/         # 17 个可运行 Python 3 示例
```

## 适配

面向 Python 3.12 语法；17 个示例脚本均通过 `py_compile` 校验并实际运行验证。

## 其他技能

- GitHub 加速下载 Skill（github-fast-download）：[skills/github-fast-download/](https://github.com/wjl-china/python-basics-skill/tree/main/skills/github-fast-download/) — 多节点自动测速选路、断点续传与完整性校验的 GitHub 加速下载技能。
- Windows 11 ARM64 OEM 跨版本升级与激活修复（win11-arm64-oem-upgrade-recovery）：[skills/win11-arm64-oem-upgrade-recovery/](https://github.com/wjl-china/python-basics-skill/tree/main/skills/win11-arm64-oem-upgrade-recovery/) — 面向自带正版 OEM/数字许可证的 ARM64 设备，排查 23H2→26H2 就地升级卡住、SKU 错配与激活失败，含只读检查脚本与排查手册。
