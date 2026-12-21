"""练习题：模拟电子邮箱的收件箱功能。

运行：python inbox_simulation.py
"""


def show_menu() -> None:
    print("\n=== 收件箱 ===")
    print("1. 查看邮件")
    print("2. 写邮件")
    print("3. 删除邮件")
    print("0. 退出")


def main() -> None:
    inbox = []  # 每封邮件是一个字典

    while True:
        show_menu()
        choice = input("请选择：")

        if choice == "1":
            if not inbox:
                print("收件箱是空的。")
            for i, mail in enumerate(inbox, start=1):
                status = "已读" if mail["read"] else "未读"
                print(f"{i}. [{status}] {mail['from']}: {mail['subject']}")

        elif choice == "2":
            sender = input("发件人：")
            subject = input("主题：")
            inbox.append({"from": sender, "subject": subject, "read": False})
            print("邮件已收到。")

        elif choice == "3":
            if not inbox:
                print("没有可删除的邮件。")
                continue
            index = int(input("输入要删除的邮件编号：")) - 1
            if 0 <= index < len(inbox):
                removed = inbox.pop(index)
                print(f"已删除：{removed['subject']}")
            else:
                print("编号无效。")

        elif choice == "0":
            print("再见！")
            break

        else:
            print("无效选择，请重试。")


if __name__ == "__main__":
    main()
