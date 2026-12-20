"""简单计算器：支持加、减、乘、除。

运行：python calculator.py
"""


def calculate(a: float, b: float, op: str) -> float:
    """根据运算符 op 计算 a 和 b 的结果。"""
    if op == "+":
        return a + b
    elif op == "-":
        return a - b
    elif op == "*":
        return a * b
    elif op == "/":
        if b == 0:  # 除数为 0 时不能计算，先拦住
            raise ValueError("除数不能为 0")
        return a / b
    else:
        raise ValueError(f"不支持的运算符：{op}")


def main() -> None:
    print("=== 简单计算器 ===")
    a = float(input("请输入第一个数："))
    op = input("请输入运算符 (+ - * /)：")
    b = float(input("请输入第二个数："))
    try:
        result = calculate(a, b, op)
        print(f"结果：{a} {op} {b} = {result}")
    except ValueError as e:
        print(f"计算失败：{e}")


if __name__ == "__main__":
    main()
