#   mojo run -I src -I packages examples/hello.mojo   (after adding it / 追加したあと)
from oboro.shiori import MemoryBook
from oboro_hello import greeting


def main() raises:
    var book = MemoryBook(dim=2)
    var hero: List[Float32] = [1, 0]
    print("Day 1: ", greeting(book, hero, today=1))
    _ = book.remember("The hero helped me.", hero, importance=0.3, day=1)
    print("Day 2: ", greeting(book, hero, today=2))
    print("Day 30:", greeting(book, hero, today=30))
