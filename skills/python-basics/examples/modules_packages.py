"""模块与包的导入和使用演示。

运行：python modules_packages.py
"""

import math                      # 整个模块导入，用 math.xxx 访问
from datetime import datetime    # 从模块导入具体名字，可直接使用
import random as rnd             # 起别名，简化书写


def main() -> None:
    # 1. 整模块导入：名字空间清晰
    print("圆周率：", math.pi)
    print("16 的平方根：", math.sqrt(16))

    # 2. 从模块导入：写起来更短
    print("现在时间：", datetime.now().strftime("%Y-%m-%d %H:%M:%S"))

    # 3. 别名：random 变成 rnd
    print("随机整数：", rnd.randint(1, 10))

    # 4. 自定义模块：把常用函数写进 mytools.py，再 import mytools
    #    这里用一个函数模拟自定义模块里的工具函数
    print("模块名：", __name__)


if __name__ == "__main__":
    main()
