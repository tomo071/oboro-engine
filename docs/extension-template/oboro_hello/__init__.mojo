"""An example Oboro extension. Copy this folder to start your own.
Oboro の拡張のお手本です。このフォルダをコピーして始めてください。
"""

from oboro.shiori import MemoryBook


def greeting(book: MemoryBook, hero: List[Float32], today: Float32) raises -> String:
    """What an NPC says when the hero walks in.

    `hero` is the vector that means "this hero". If any clear memory of the
    hero comes to mind, the NPC greets them like an old friend.
    """
    var found = book.recall(hero, today)
    if len(found) > 0 and found[0].strength >= 0.6:
        return "Welcome back! / おかえり！"
    if len(found) > 0:
        return "Have we met before? / どこかで会ったかな？"
    return "Nice to meet you. / はじめまして。"
