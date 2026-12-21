"""面向对象编程基础：类与对象。

运行：python oop_basics.py
"""


class Dog:
    """一个简单的狗类。"""

    def __init__(self, name: str, age: int) -> None:
        """构造方法：创建对象时自动调用，用 self 保存属性。"""
        self.name = name
        self.age = age

    def bark(self) -> None:
        """实例方法：打印狗叫。"""
        print(f"{self.name}（{self.age}岁）说：汪汪！")


if __name__ == "__main__":
    dog1 = Dog("小黄", 3)     # 创建对象（实例化）
    dog2 = Dog("小白", 5)
    dog1.bark()
    dog2.bark()
