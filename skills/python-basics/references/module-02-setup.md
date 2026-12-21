# 模块 2：环境搭建与配置

## 教学目标

让学习者装好 Python 3、选好编辑器，并知道三种运行代码的方式。

## 知识点

1. **安装解释器**：从 python.org 下载 Python 3；安装时勾选 "Add Python to PATH"（Windows 必选）。安装后用 `python --version` 验证（macOS/Linux 用 `python3 --version`）。
2. **验证安装**：命令行执行 `python --version`，能看到 `Python 3.x` 即成功。
3. **编辑器**：新手推荐 VS Code 或 PyCharm 社区版；只需一个能写纯文本的编辑器即可，记事本也行。
4. **三种运行方式**：
   - REPL：命令行输入 `python` 进入交互环境，适合试一小段。
   - 脚本：把代码存成 `hello.py`，执行 `python hello.py`。
   - IDE：在编辑器里点「运行」。
5. **虚拟环境（可选，进阶）**：`python -m venv .venv` 创建隔离环境，避免项目之间依赖冲突；Windows 用 `.venv\Scripts\activate` 激活。

## 最小可运行示例

```python
# 保存为 hello.py，然后运行：python hello.py
import sys

print("当前 Python 版本：", sys.version.split()[0])
print("脚本运行成功！")
```

逐行拆解：`import sys` 引入标准库模块；`sys.version` 是版本字符串，`.split()[0]` 取第一段。

## 常见坑

- 提示 `python` 不是内部命令：安装时没勾 PATH，或需要用 `py` 启动器（Windows）。
- 在 REPL 里粘贴多行代码容易缩进错乱——多行代码请写进 `.py` 文件运行。

## 小练习（先给思路，再给答案）

**思路**：新建一个 `check.py`，打印当前 Python 版本，然后用自己的方式运行它（命令行或编辑器）。

**答案**：照抄上面的最小示例即可。

## 下一步

进入 [模块 3：基本数据类型和操作](module-03-data-types.md)，开始学变量和数据。
