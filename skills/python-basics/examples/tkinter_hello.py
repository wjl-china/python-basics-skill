"""用 tkinter 创建一个简单图形界面。

运行：python tkinter_hello.py
"""

import tkinter as tk


def on_click() -> None:
    """按钮点击后更新标签文字。"""
    label.config(text="你点击了按钮！")


def main() -> None:
    root = tk.Tk()              # 创建主窗口
    root.title("我的第一个 GUI")  # 设置标题
    root.geometry("300x150")    # 设置窗口大小

    label = tk.Label(root, text="你好，Tkinter！")
    label.pack(pady=15)         # 用 pack 自动排列

    button = tk.Button(root, text="点我", command=on_click)
    button.pack()

    root.mainloop()             # 进入事件循环，窗口保持显示


if __name__ == "__main__":
    main()
