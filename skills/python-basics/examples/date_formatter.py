"""命令行工具：格式化日期和时间。

运行：python date_formatter.py [日期字符串]
不带参数时使用当前时间；带参数时解析 YYYY-MM-DD 格式。
"""

import sys
from datetime import datetime


def format_now(fmt: str = "%Y-%m-%d %H:%M:%S") -> str:
    """按指定格式返回当前时间字符串。"""
    return datetime.now().strftime(fmt)


def parse_date(text: str) -> str:
    """把 YYYY-MM-DD 解析成中文日期，失败返回提示。"""
    try:
        date = datetime.strptime(text, "%Y-%m-%d")
        return date.strftime("%Y年%m月%d日")
    except ValueError:
        return "日期格式错误，请用 YYYY-MM-DD，例如 2026-01-01"


if __name__ == "__main__":
    print("当前时间：", format_now())
    print("中文格式：", format_now("%Y年%m月%d日 %H点%M分"))
    if len(sys.argv) > 1:
        print("解析结果：", parse_date(sys.argv[1]))
