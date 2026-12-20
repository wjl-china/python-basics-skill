"""文件操作：读取和写入文本文件。

运行：python file_io.py
"""

from pathlib import Path

FILE_PATH = Path(__file__).with_name("demo.txt")


def write_file() -> None:
    """写入文本文件（w 模式会覆盖原内容）。"""
    with FILE_PATH.open("w", encoding="utf-8") as f:
        f.write("第一行：你好，Python！\n")
        f.write("第二行：文件操作很简单。\n")
    print("写入完成。")


def append_file() -> None:
    """追加内容（a 模式不会清空原文件）。"""
    with FILE_PATH.open("a", encoding="utf-8") as f:
        f.write("第三行：这是追加的内容。\n")
    print("追加完成。")


def read_file() -> None:
    """逐行读取并打印。"""
    with FILE_PATH.open("r", encoding="utf-8") as f:
        for line in f:
            print(line.strip())   # strip() 去掉行尾换行符


if __name__ == "__main__":
    write_file()
    append_file()
    read_file()
