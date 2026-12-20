"""猜数字游戏：练习循环和条件语句。

运行：python guess_number.py
"""


def main():
    import random

    secret = random.randint(1, 100)   # 随机生成 1~100 的答案
    max_attempts = 6                  # 最多猜 6 次

    for attempt in range(1, max_attempts + 1):
        # 容错：输入不是数字就重猜这一次，不浪费机会；
        # 用户中途退出（Ctrl+C / 输入结束）就优雅停止。
        while True:
            try:
                raw = input(f"第 {attempt} 次，猜一个 1~100 的数字：")
            except (EOFError, KeyboardInterrupt):
                print("\n已退出游戏。")
                return
            try:
                guess = int(raw)
                break
            except ValueError:
                print("请输入一个整数，例如 42。")

        if guess == secret:
            print("猜对了！")
            return
        elif guess < secret:
            print("太小了，再大一点。")
        else:
            print("太大了，再小一点。")
    else:
        # for 循环正常结束（没 return）才执行这里
        print(f"次数用完，答案是 {secret}。")


if __name__ == "__main__":
    main()
