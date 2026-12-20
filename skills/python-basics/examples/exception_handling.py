"""异常处理机制：try-except-finally 演示。

运行：python exception_handling.py
"""


def safe_divide(a: str, b: str) -> None:
    """把输入转成数字并做除法，捕获可能的错误。"""
    try:
        x = float(a)
        y = float(b)
        print(f"{x} / {y} = {x / y}")
    except ValueError:
        print("输入错误：请输入数字。")
    except ZeroDivisionError:
        print("计算错误：除数不能为 0。")
    finally:
        print("本次计算结束。\n")   # 无论是否出错都会执行


safe_divide("10", "2")      # 正常
safe_divide("10", "abc")    # 触发 ValueError
safe_divide("10", "0")      # 触发 ZeroDivisionError
