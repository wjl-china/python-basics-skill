# 模块 6：图形用户界面（GUI）编程

## 教学目标

用标准库 `tkinter` 做出可交互的桌面窗口，理解控件、布局和事件绑定。

## 知识点

1. **Tkinter**：Python 自带的 GUI 库，无需额外安装，适合新手。
2. **三步骨架**：`root = tk.Tk()` 建主窗口 → 创建并摆放控件 → `root.mainloop()` 进入事件循环。
3. **常用控件**：`Label`（文字）、`Button`（按钮）、`Entry`（单行输入）、`Text`（多行文本）。
4. **布局**：`pack()` 自动排列、`grid()` 表格排列、`place()` 绝对定位；新手先用 `pack()`。
5. **事件绑定**：`command=函数名` 给按钮绑定点击回调；或用 `widget.bind("<事件>", 处理函数)`。
6. **获取输入**：`entry.get()` 取输入框内容；更新标签用 `label.config(text=...)`。

## 教学脚本

- 最小 Tkinter 窗口 + 按钮交互 → `examples/tkinter_hello.py`（对应 核5）

逐行拆解时强调：`root.mainloop()` 必须放在最后，窗口才会保持显示并响应操作。

## 常见坑

- 忘了调用 `mainloop()`，窗口一闪而过。
- 在回调里修改控件要先取得它的引用（保存成变量），不要现找。
- GUI 程序里不要用 `input()` 弹命令行输入，应该用 `Entry` 控件。
- 无桌面环境（纯服务器）运行时会报 `TclError: no display name`，属正常限制，说明即可。

## 小练习（先给思路，再给答案）

**思路**：在 `tkinter_hello.py` 基础上加一个 `Entry`，点击按钮后把输入内容显示在 `Label` 上。

**答案**：

```python
import tkinter as tk

def show():
    label.config(text=f"你输入了：{entry.get()}")

root = tk.Tk()
root.title("回声小程序")
entry = tk.Entry(root)
entry.pack()
tk.Button(root, text="显示", command=show).pack()
label = tk.Label(root, text="等待输入…")
label.pack()
root.mainloop()
```

## 下一步

进入 [模块 7：示例项目和练习](module-07-projects-exercises.md)，用综合项目巩固所学。
