"""用循环计算斐波那契数列的前 20 个数字。

运行：python fibonacci.py
"""


def fibonacci(n: int) -> list[int]:
    """返回斐波那契数列的前 n 项。"""
    if n <= 0:
        return []
    if n == 1:
        return [0]

    sequence = [0, 1]            # 前两项固定
    for _ in range(2, n):        # 从第三项开始算，循环 n-2 次
        next_value = sequence[-1] + sequence[-2]
        sequence.append(next_value)
    return sequence


if __name__ == "__main__":
    result = fibonacci(20)
    print(f"斐波那契数列前 20 项：{result}")
    print("共", len(result), "个数字")
