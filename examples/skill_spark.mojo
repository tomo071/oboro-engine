# A tiny battle where the hero sparks new skills 💡
# 戦いの中で新しい技を閃く、小さなバトル
#
#   mojo run -I src examples/skill_spark.mojo       a new battle every time
#   mojo run -I src examples/skill_spark.mojo 7     replay battle number 7
#
# Skills and situations share the same 5 numbers:
#   [sharp, heavy, cold, reach, desperate]

from std.random import random_float64, seed
from std.sys import argv
from std.time import perf_counter_ns

from oboro.spark import SparkBook

comptime HERO_HP = 50


struct Enemy(Copyable, Movable):
    var name: String
    var hp: Int
    var attack: Int
    var weakness: List[Float32]
    """What kind of skill works well against it."""

    def __init__(
        out self, name: String, hp: Int, attack: Int, var weakness: List[Float32]
    ):
        self.name = name
        self.hp = hp
        self.attack = attack
        self.weakness = weakness^


def make_book() raises -> SparkBook:
    var book = SparkBook(dim=5)
    var slash: List[Float32] = [1.0, 0.3, 0.0, 0.2, 0.0]
    var wind: List[Float32] = [0.6, 0.0, 0.0, 1.0, 0.0]
    var shell: List[Float32] = [0.2, 1.0, 0.0, 0.0, 0.0]
    var frost: List[Float32] = [0.6, 0.0, 1.0, 0.0, 0.0]
    var ember: List[Float32] = [0.4, 0.4, 0.2, 0.2, 1.0]
    _ = book.add("Slash / 斬る", slash, known=True)
    _ = book.add("Wind Slicer / 風裂き", wind)
    _ = book.add("Shell Breaker / 殻砕き", shell)
    _ = book.add("Frost Edge / 霜の刃", frost)
    _ = book.add("Last Ember / 最後の残り火", ember)
    return book^


def fight(mut book: SparkBook, var enemy: Enemy, mut hero_hp: Int) raises:
    print("\n==", enemy.name, "appears! ==")
    while enemy.hp > 0 and hero_hp > 0:
        # The situation: what works on this enemy + how much trouble we are in.
        var situation = enemy.weakness.copy()
        situation[4] = 1.5 * (1 - Float32(hero_hp) / HERO_HP)

        var skill: Int
        var sparked = book.try_spark(situation, luck=Float32(random_float64()))
        if sparked:
            skill = sparked.value()
            print("  💡 !!! New skill:", book.names[skill])
        else:
            skill = book.closest(situation, known=True).value().index

        # A skill that fits the enemy hits harder.
        var fit = max(book.fit(skill, situation), 0)
        var damage = Int(4 + 10 * fit)
        enemy.hp -= damage
        print("  Hero uses", book.names[skill], "->", damage, "damage")

        if enemy.hp > 0:
            hero_hp -= enemy.attack
            print("    It hits back. Hero HP:", max(hero_hp, 0))


def main() raises:
    var number = Int(perf_counter_ns() % 10000)
    if len(argv()) > 1:
        number = Int(argv()[1])
    seed(number)
    print("Battle number", number, "(pass this number to replay it)")

    var book = make_book()
    var hero_hp = HERO_HP
    var enemies: List[Enemy] = [
        Enemy("Bat Flock / こうもりの群れ", 45, 4, [0.5, 0.0, 0.0, 1.0, 0.0]),
        Enemy("Rock Crab / 岩ガニ", 60, 6, [0.1, 1.0, 0.0, 0.0, 0.0]),
        Enemy("Lava Newt / 溶岩イモリ", 60, 7, [0.4, 0.0, 1.0, 0.1, 0.0]),
    ]
    for i in range(len(enemies)):
        fight(book, enemies[i].copy(), hero_hp)
        if hero_hp <= 0:
            print("\nThe hero runs back to the inn... / 勇者は宿屋へ逃げ帰った…")
            break
        hero_hp = min(hero_hp + 25, HERO_HP)
    if hero_hp > 0:
        print("\nThe hero wins! / 勇者の勝利！")

    print("\nSkills / 覚えた技:")
    for i in range(len(book)):
        print("  ", book.names[i] if book.known[i] else String("???"))
