from std.testing import assert_equal

from oboro.shiori import MemoryBook
from oboro_hello import greeting


def main() raises:
    var book = MemoryBook(dim=2)
    var hero: List[Float32] = [1, 0]
    assert_equal(greeting(book, hero, 1), "Nice to meet you. / はじめまして。")
    _ = book.remember("The hero helped me.", hero, importance=0.3, day=1)
    assert_equal(greeting(book, hero, 2), "Welcome back! / おかえり！")
    assert_equal(greeting(book, hero, 30), "Have we met before? / どこかで会ったかな？")
    var stranger: List[Float32] = [0, 1]
    assert_equal(greeting(book, stranger, 2), "Nice to meet you. / はじめまして。")
    print("All hello tests passed.")
