"""标准库模块应用：datetime、math、random。

运行：python stdlib_modules.py
"""

import datetime
import math
import random


def main() -> None:
    # datetime：日期和时间
    now = datetime.datetime.now()
    print("datetime 当前时间：", now.strftime("%Y-%m-%d %H:%M:%S"))
    print("datetime 明天：", (now + datetime.timedelta(days=1)).date())

    # math：数学运算
    print("math 圆周率：", math.pi)
    print("math 平方根：", math.sqrt(81))
    print("math 向上取整：", math.ceil(4.2))

    # random：随机数
    print("random 随机小数：", round(random.random(), 3))
    print("random 1~10 整数：", random.randint(1, 10))
    print("random 随机选一个：", random.choice(["苹果", "香蕉", "橘子"]))


if __name__ == "__main__":
    main()
