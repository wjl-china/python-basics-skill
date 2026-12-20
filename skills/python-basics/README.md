# Python 编程入门宝典（python-basics）

面向 Python 新手的 **Agent Skill**：这是一套**给 AI 当老师用的指令**——
把本技能装进支持 Agent Skill 的 AI 助手后，AI 会按新手友好的节奏教你
Python 编程，而不是把一大堆代码直接倒给你。

作者：武建良　许可证：MIT

## 这是什么

它不是给人自学看的电子书，而是**教 AI 如何当 Python 老师**的一组指令：

- 先判断你的基础（零基础 / 写过别的语言 / 有一点 Python 经验）
- 一次只讲一个概念，不堆砌
- 每个概念按固定节奏讲：一句话定位 → 最小可运行示例 → 逐行拆解 → 常见坑 → 小练习（先思路后答案）
- 覆盖 7 个模块、17 个常见入门问题，全部配可运行示例

## 覆盖内容

1. Python 编程简介
2. 环境搭建与配置
3. 基本数据类型和操作
4. 控制流（循环、条件、异常处理）
5. 函数和模块
6. 图形用户界面（Tkinter）
7. 示例项目和练习（计算器、回文、斐波那契、CSV、文件读写、OOP、猜数字、收件箱等）

## 怎么用

把整个 `python-basics` 目录放到 AI 助手的技能目录（例如 DeepSeek Harness 的
`~/.agents/skills/python-basics/`），重启或等待热加载即可。之后直接问 Python
问题会自动触发，也可以点名使用。

例如：
- “我要学 Python” —— 会从零开始、按你的基础教
- “怎么用循环打印 1 到 10”
- “写个判断回文的函数”
- “列表和字典有什么区别”

## 目录结构

```
python-basics/
├── SKILL.md          # 技能主文件：给 AI 的教学指令
├── README.md         # 本说明
├── LICENSE           # MIT 许可证
├── references/       # 7 个模块讲义 + 17 条提示词映射表
│   ├── module-01-intro.md
│   ├── module-02-setup.md
│   ├── module-03-data-types.md
│   ├── module-04-control-flow.md
│   ├── module-05-functions-modules.md
│   ├── module-06-gui.md
│   ├── module-07-projects-exercises.md
│   └── prompt-map.md
└── examples/         # 17 个可运行的 Python 3 示例脚本
```

## 适配

面向 Python 3.12 语法；示例脚本均通过 `py_compile` 校验并实际运行验证。
