"""函数：搜索并替换文本字符串中的特定单词。

运行：python search_replace.py
"""


def replace_word(text: str, old: str, new: str) -> str:
    """把 text 中所有的 old 替换成 new，返回新字符串。"""
    return text.replace(old, new)


def count_word(text: str, word: str) -> int:
    """统计 word 在 text 中出现的次数。"""
    return text.count(word)


if __name__ == "__main__":
    article = "Python is great. Python is easy. I love Python."
    old_word = "Python"
    new_word = "编程"

    print("原文本：", article)
    print(f"'{old_word}' 出现次数：", count_word(article, old_word))
    print("替换后：", replace_word(article, old_word, new_word))
