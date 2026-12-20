"""示例项目：用 Python 处理 CSV 文件（通讯录）。

运行：python csv_project.py
会在脚本同目录生成 contacts.csv
"""

import csv
from pathlib import Path

CSV_PATH = Path(__file__).with_name("contacts.csv")


def write_contacts() -> None:
    """写入示例通讯录数据。"""
    rows = [
        {"name": "小明", "phone": "138-0000-0001"},
        {"name": "小红", "phone": "138-0000-0002"},
    ]
    with CSV_PATH.open("w", newline="", encoding="utf-8") as f:
        writer = csv.DictWriter(f, fieldnames=["name", "phone"])
        writer.writeheader()       # 写入表头
        writer.writerows(rows)     # 写入多行
    print("已写入", CSV_PATH)


def read_contacts() -> None:
    """读回并打印通讯录内容。"""
    with CSV_PATH.open("r", newline="", encoding="utf-8") as f:
        reader = csv.DictReader(f)
        for row in reader:
            print(f"{row['name']}: {row['phone']}")


def main() -> None:
    write_contacts()
    read_contacts()


if __name__ == "__main__":
    main()
