# 模块 5：函数和模块

## 教学目标

学会定义函数、传参与返回，理解模块与包，能用标准库解决常见任务。

## 知识点

1. **函数**：`def 函数名(参数):` 定义，`return` 返回值；函数让代码可复用、可测试。
2. **参数**：位置参数、默认参数（`def f(x, y=2)`）、关键字参数；先讲位置参数，再引默认。
3. **`import`**：`import math` 后用 `math.sqrt()`；`from math import sqrt` 后可直接用 `sqrt()`；`import random as r` 起别名。
4. **模块 vs 包**：一个 `.py` 文件就是模块；含 `__init__.py`（或命名空间包）的文件夹是包，用 `包.模块` 导入。
5. **自定义模块**：把函数写进 `mytools.py`，在别的脚本里 `import mytools` 即可用。
6. **标准库三件套**：`datetime`（日期）、`math`（数学）、`random`（随机）。

## 教学脚本

| 概念 | 脚本 | 对应提示词 |
|---|---|---|
| 计算器四则运算（含除零保护） | `examples/calculator.py` | 核1 |
| 回文字符串判断函数 | `examples/palindrome.py` | 核3 |
| 模块与包导入演示 | `examples/modules_packages.py` | 核4 |
| 搜索替换字符串函数 | `examples/search_replace.py` | 额7 |
| `datetime`/`math`/`random` 应用 | `examples/stdlib_modules.py` | 额10 |

## 常见坑

- 定义函数时写了参数但调用时漏传 → `TypeError`。
- `return` 之后的代码不会执行；没有 `return` 的函数返回 `None`。
- 导入本地模块时，脚本要和模块在同一目录，且不要用 `list.py`、`math.py` 这类和标准库重名的文件名。

## 小练习（先给思路，再给答案）

**思路**：写一个 `is_palindrome(s)`，先把字符串统一大小写、去掉空格，再比较 `s == s[::-1]`。

**答案**：见 `examples/palindrome.py`。

## 下一步

进入 [模块 6：图形用户界面（GUI）编程](module-06-gui.md)，给程序做一个窗口。
