# 17 条提示词 → 7 个模块映射表

所有示例问题都已归到模块，并对应 `examples/` 下可运行、已通过 `py_compile` 的脚本。

| # | 提示词（用户原话） | 模块 | 示例脚本 |
|---|---|---|---|
| 核1 | 请编写一个Python程序，实现一个简单的计算器，支持加、减、乘、除运算。 | 模块 5 函数和模块 | `examples/calculator.py` |
| 核2 | 如何使用Python的循环语句来打印1到10的数字？ | 模块 4 控制流 | `examples/print_1_to_10.py` |
| 核3 | 编写一个函数，用于检查一个字符串是否为回文。 | 模块 5 函数和模块 | `examples/palindrome.py` |
| 核4 | 介绍Python中的模块和包，以及如何导入和使用它们。 | 模块 5 函数和模块 | `examples/modules_packages.py` |
| 核5 | 创建一个简单的图形界面，使用Python的Tkinter库。 | 模块 6 GUI 编程 | `examples/tkinter_hello.py` |
| 核6 | 提供一个示例项目，展示如何使用Python处理CSV文件。 | 模块 7 示例项目和练习 | `examples/csv_project.py` |
| 核7 | 练习题：编写一个程序，模拟电子邮箱的收件箱功能。 | 模块 7 示例项目和练习 | `examples/inbox_simulation.py` |
| 额1 | 解释Python中的变量和数据类型，包括整数、浮点数、字符串和布尔值。 | 模块 3 基本数据类型 | `examples/variables_types.py` |
| 额2 | 演示如何使用Python的列表、元组和字典，以及它们之间的区别。 | 模块 3 基本数据类型 | `examples/collections.py` |
| 额3 | 编写一个程序，使用循环结构来计算斐波那契数列的前20个数字。 | 模块 4 控制流 | `examples/fibonacci.py` |
| 额4 | 介绍Python中的异常处理机制，并演示如何使用try-except语句。 | 模块 4 控制流 | `examples/exception_handling.py` |
| 额5 | 如何使用Python的文件操作功能来读取和写入文本文件。 | 模块 7 示例项目和练习 | `examples/file_io.py` |
| 额6 | 创建一个简单的命令行工具，用于格式化日期和时间。 | 模块 7 示例项目和练习 | `examples/date_formatter.py` |
| 额7 | 编写一个函数，用于搜索和替换文本字符串中的特定单词。 | 模块 5 函数和模块 | `examples/search_replace.py` |
| 额8 | 介绍Python中的面向对象编程概念，包括类和对象。 | 模块 7 示例项目和练习 | `examples/oop_basics.py` |
| 额9 | 创建一个简单的游戏，例如猜数字游戏，来练习循环和条件语句的使用。 | 模块 4 控制流 | `examples/guess_number.py` |
| 额10 | 讨论Python中的标准库模块，如datetime、math和random，以及它们在编程中的应用。 | 模块 5 函数和模块 | `examples/stdlib_modules.py` |

## 各模块覆盖的提示词数量

- 模块 1 简介：基础认知（无对应提问，作为入门铺垫）
- 模块 2 环境搭建：基础准备（无对应提问，作为入门铺垫）
- 模块 3 数据类型：额1、额2（2 条）
- 模块 4 控制流：核2、额3、额4、额9（4 条）
- 模块 5 函数和模块：核1、核3、核4、额7、额10（5 条）
- 模块 6 GUI：核5（1 条）
- 模块 7 项目和练习：核6、核7、额5、额6、额8（5 条）

合计：7 + 10 = 17 条，全部覆盖。
