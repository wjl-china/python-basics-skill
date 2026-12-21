# 模块 4：控制流

## 教学目标

掌握条件判断、循环、异常处理，并据此写出斐波那契、猜数字等小程序。

## 知识点

1. **条件语句**：`if` / `elif` / `else`，靠缩进（通常 4 空格）表示代码块，条件后要写冒号 `:`。
2. **比较与逻辑运算符**：`== != > < >= <=`，`and or not`。
3. **`for` 循环**：`for i in range(10):` 遍历序列或数字范围，`range(a, b)` 含头不含尾。
4. **`while` 循环**：条件为真时反复执行；注意在循环里改条件，避免死循环。
5. **`break` / `continue`**：提前跳出本轮 / 跳过本轮剩余代码。
6. **异常处理**：`try:` 放可能出错的代码，`except 错误类型 as e:` 捕获并处理，`finally:` 无论是否出错都执行。除零是 `ZeroDivisionError`，输入转换失败是 `ValueError`。

## 教学脚本

| 概念 | 脚本 | 对应提示词 |
|---|---|---|
| `for` + `range` 打印 1–10 | `examples/print_1_to_10.py` | 核2 |
| 循环累加生成斐波那契前 20 项 | `examples/fibonacci.py` | 额3 |
| `try-except` 异常处理 | `examples/exception_handling.py` | 额4 |
| `while` + `if` 猜数字游戏 | `examples/guess_number.py` | 额9 |

## 常见坑

- 忘记冒号 `:` 或缩进不一致 → `IndentationError` / `SyntaxError`。
- `range(1, 10)` 不含 10；要打印 1–10 得写 `range(1, 11)`。
- `while` 循环里忘记更新计数变量会卡死；开发时可用 `max_attempts` 限制次数。
- `except:` 空泛捕获会吞掉真正的 bug，尽量写明具体异常类型。

## 小练习（先给思路，再给答案）

**思路**：用 `while` 循环让用户猜 1–100 的数字，根据提示调大/调小，猜对或超过 6 次就结束。

**答案**：见 `examples/guess_number.py`，先自己写，再看答案对照。

## 下一步

进入 [模块 5：函数和模块](module-05-functions-modules.md)，把代码打包复用。
