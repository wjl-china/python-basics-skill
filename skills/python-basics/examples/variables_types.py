"""变量与四种基本数据类型：int、float、str、bool。

运行：python variables_types.py
"""

# 1. 变量：给数据起名字
age = 18                # int 整数
height = 1.75           # float 浮点数
name = "小明"           # str 字符串
is_student = True       # bool 布尔值（注意首字母大写）

# 2. 用 type() 查看类型
for value in (age, height, name, is_student):
    print(f"{value!r} 的类型是 {type(value).__name__}")

# 3. 常见运算
print("加法：", 3 + 5)
print("除法：", 7 / 2)    # 3.5，结果是浮点数
print("整除：", 7 // 2)   # 3，只取整数部分
print("取余：", 7 % 2)    # 1，余数
print("幂运算：", 2 ** 3)  # 8

# 4. f-string 把变量拼进文字
print(f"{name}今年{age}岁，身高{height}米，是学生：{is_student}")
