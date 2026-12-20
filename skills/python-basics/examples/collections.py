"""列表、元组、字典的用法与区别。

运行：python collections.py
"""

# 列表 list：有序、可修改——像购物清单
fruits = ["苹果", "香蕉", "橘子"]
fruits.append("葡萄")            # 追加元素
fruits[0] = "西瓜"               # 按下标修改（下标从 0 开始）
print("列表：", fruits)

# 元组 tuple：有序、不可修改——像身份证号
coordinates = (30.5, 114.3)
print("元组：", coordinates, "第一个值：", coordinates[0])
# coordinates[0] = 0         # 取消注释会报错：元组不支持修改

# 字典 dict：键值对，按名字查——像通讯录
person = {"name": "小明", "age": 18, "city": "武汉"}
person["age"] = 19               # 修改已有键
person["job"] = "学生"           # 增加新键
print("字典：", person)
print("姓名：", person["name"])

# 三者区别一句话
print("列表可改、元组不可改、字典按键取值")
