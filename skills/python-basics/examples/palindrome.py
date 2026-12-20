"""判断一个字符串是否为回文（正读反读都一样）。

运行：python palindrome.py
"""


def is_palindrome(text: str) -> bool:
    """忽略大小写和空格后判断是否为回文。"""
    cleaned = text.replace(" ", "").lower()  # 统一小写、去空格
    return cleaned == cleaned[::-1]           # [::-1] 得到反转字符串


def main() -> None:
    samples = ["level", "上海自来水来自海上", "A man a plan a canal Panama", "hello"]
    for s in samples:
        result = "是回文" if is_palindrome(s) else "不是回文"
        print(f"{s!r} -> {result}")


if __name__ == "__main__":
    main()
