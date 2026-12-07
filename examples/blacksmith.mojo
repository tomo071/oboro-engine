# A blacksmith who remembers you 🔨
# あなたを覚えている鍛冶屋
#
#   mojo run -I src examples/blacksmith.mojo          play it yourself
#   mojo run -I src examples/blacksmith.mojo 1 30     deed 1, back after 30 days
#
# Memories and situations share the same 5 numbers:
#   [this hero, my family, shopping, trouble, village news]

from std.sys import argv

from oboro.shiori import MemoryBook, Recall

comptime PRICE = 100


def remember_day_one(mut book: MemoryBook, deed: Int) raises -> Int:
    """Fill his head, and return which memory is about the hero."""
    # Everyday life. The blacksmith has other things in his head, too.
    var cart: List[Float32] = [0, 0, 0.5, 0.3, 1]
    var bread: List[Float32] = [0, 1, 0, 0, 0.3]
    _ = book.remember("The miller's cart broke.", cart, 0.2, day=1)
    _ = book.remember("My daughter baked bread.", bread, 0.4, day=1)

    # What the hero did.
    if deed == 1:
        var v: List[Float32] = [1, 1, 0, 0, 0]
        return book.remember("The hero saved my daughter.", v, 1.0, day=1)
    if deed == 2:
        var v: List[Float32] = [1, 0, 1, 0, 0]
        return book.remember("The hero bought ten nails.", v, 0.1, day=1)
    if deed == 3:
        var v: List[Float32] = [1, 0, 0, 1, 0]
        return book.remember("The hero broke my hammer and ran.", v, 0.5, day=1)
    raise Error("Please choose 1, 2 or 3 / 1〜3 を選んでください")


def talk(deed: Int, found: List[Recall]) -> Int:
    """Say something that fits the memory, and return the price of a sword."""
    if len(found) == 0:
        print("  Welcome, traveler. First time here?")
        print("  「いらっしゃい、旅の人。うちは初めてかい？」")
        return PRICE

    # A faded memory makes him unsure. That is the "oboro" (hazy) part.
    var clear = found[0].strength >= 0.6
    if deed == 1:
        print("  You! You saved my daughter! I will never forget that.")
        print("  「あんた！ 娘を助けてくれた人だ！ 一生忘れないよ」")
        return PRICE - 30
    if deed == 2:
        if clear:
            print("  Back already? How were those ten nails?")
            print("  「おっ、また来たね。この前の釘 10 本、どうだった？」")
            return PRICE - 5
        print("  Hmm, have we met? You bought... something small?")
        print("  「はて、どこかで会ったかな…何か小さな物を買ってくれたような…」")
        return PRICE
    if clear:
        print("  YOU! You broke my hammer and ran away!")
        print("  「お前！ 俺の金槌を壊して逃げたやつだな！」")
        return PRICE + 30
    print("  Strange... I can't say why, but your face makes me angry.")
    print("  「妙だな…理由は思い出せんが、あんたの顔を見ると腹が立つ」")
    return PRICE + 10


def visit(deed: Int, days: Int) raises:
    var book = MemoryBook(dim=5)
    var about_hero = remember_day_one(book, deed)

    # Now: this hero walks in to buy a sword.
    var situation: List[Float32] = [1, 0.2, 0.3, 0, 0]
    var found = book.recall(situation, today=Float32(1 + days))
    if len(found) > 0 and found[0].index != about_hero:
        found.clear()  # he is thinking of something else

    print("\n==", days, "days later /", days, "日後 ==")
    var price = talk(deed, found)
    print("  Sword / 剣:", price, "gold")
    if len(found) > 0:
        print(
            "  (in his head: \"",
            book.memories[found[0].index].text,
            "\" strength ",
            found[0].strength,
            ")",
            sep="",
        )
    else:
        print("  (in his head: nothing about you / あなたの記憶はもうない)")


def main() raises:
    if len(argv()) == 3:
        visit(Int(argv()[1]), Int(argv()[2]))
        return

    print("Day 1. What do you do in the village? / 1日目。村で何をする？")
    print("  1: Save the blacksmith's daughter / 鍛冶屋の娘を助ける")
    print("  2: Buy ten nails / 釘を 10 本買う")
    print("  3: Break his hammer and run / 金槌を壊して逃げる")

    var deed: String
    var days: String
    try:
        deed = input("> ")
        print("How many days until you come back? / 何日後にまた来る？")
        days = input("> ")
    except:
        # Nobody is at the keyboard (for example in CI), so show everything.
        print("(no keyboard, showing every story)")
        for d in range(1, 4):
            print("\n##### Deed", d)
            visit(d, 3)
            visit(d, 30)
            visit(d, 300)
        return
    visit(Int(deed.strip()), Int(days.strip()))
