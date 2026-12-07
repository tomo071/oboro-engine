# Walk to the blacksmith who remembers you 🔨🚶
# 歩いて会いに行く、あなたを覚えている鍛冶屋
#
#   docker compose run --rm screen mojo run -I src examples/screen/blacksmith_walk.mojo
#
# Arrow keys or WASD: walk / 矢印キーか WASD：歩く
# Space: do something     / スペース：行動する
# Esc: quit               / Esc：終わる
#
# The panel on the right shows his memories. They fade as the days go by.
# 右の欄は彼の記憶。日がたつと、文字も薄れていく。

from std.math import sqrt

from oboro_screen import Color, Key, Screen
from oboro.shiori import MemoryBook

comptime WIDTH = 960
comptime HEIGHT = 540
comptime VILLAGE_WIDTH = 640  # the rest is the memory panel
comptime TALK_TOP = 430  # the rest is the text box
comptime HERO_SIZE = 16
comptime HERO_SPEED = 220  # pixels per second
comptime REACH = 90  # how near you must be to do something
comptime NIGHTS = 10

comptime GRASS = Color(52, 84, 62)
comptime PANEL = Color(20, 22, 34)
comptime WOOD = Color(120, 84, 56)
comptime ROOF = Color(150, 70, 60)

# Places in the village.
comptime SMITH = 0
comptime DAUGHTER = 1
comptime NAILS = 2
comptime HAMMER = 3
comptime INN = 4
comptime NOWHERE = -1

# What he can remember about the hero.
comptime SAVED = "saved my girl / 娘を助けてくれた"
comptime BOUGHT = "bought nails / 釘を買ってくれた"
comptime BROKE = "broke my hammer / 金槌を壊された"


@fieldwise_init
struct Place(Copyable, Movable):
    var name: String
    var action: String
    """What Space does here."""
    var x: Float32
    var y: Float32


struct Game(Movable):
    var day: Int
    var hero_x: Float32
    var hero_y: Float32
    var places: List[Place]
    var daughter_is_safe: Bool
    var hammer_is_broken: Bool
    var smith: MemoryBook
    """What he remembers about the hero.

    Five numbers: [this hero, my family, shopping, trouble, village news]
    """
    var news: String
    """What just happened."""

    def __init__(out self) raises:
        self.day = 1
        self.hero_x = 300
        self.hero_y = 250
        self.daughter_is_safe = False
        self.hammer_is_broken = False
        self.smith = MemoryBook(dim=5)
        self.news = "Walk with the arrow keys. / 矢印キーで歩けます。"
        self.places = [
            Place("鍛冶屋 Smith", "", 520, 130),
            Place("森の娘 Girl", "Save her / 娘を助ける", 90, 110),
            Place("釘 Nails", "Buy nails / 釘を買う", 540, 300),
            Place("金槌 Hammer", "Break it / 金槌を壊す", 350, 90),
            Place("宿屋 Inn", "Sleep 10 days / 10日休む", 110, 330),
        ]

    def walk(mut self, right: Float32, down: Float32, seconds: Float32):
        """Move the hero. `right` and `down` are -1, 0 or 1."""
        var length = sqrt(right * right + down * down)
        if length == 0:
            return
        # Divide by the length, so that walking diagonally is not faster.
        var step = HERO_SPEED * seconds / length
        self.hero_x = (self.hero_x + right * step).clamp(
            HERO_SIZE, VILLAGE_WIDTH - HERO_SIZE
        )
        self.hero_y = (self.hero_y + down * step).clamp(
            HERO_SIZE, TALK_TOP - HERO_SIZE
        )

    def is_gone(self, place: Int) -> Bool:
        return (place == DAUGHTER and self.daughter_is_safe) or (
            place == HAMMER and self.hammer_is_broken
        )

    def near(self) -> Int:
        """The closest place within reach, or NOWHERE."""
        var best = NOWHERE
        var best_distance = Float32(REACH)
        for i in range(len(self.places)):
            if self.is_gone(i):
                continue
            var dx = self.places[i].x - self.hero_x
            var dy = self.places[i].y - self.hero_y
            var distance = sqrt(dx * dx + dy * dy)
            if distance < best_distance:
                best = i
                best_distance = distance
        return best

    def act(mut self, place: Int) raises:
        """Do something here. The blacksmith will remember it."""
        var today = Float32(self.day)
        if place == DAUGHTER:
            var v: List[Float32] = [1, 1, 0, 0, 0]
            _ = self.smith.remember(SAVED, v, 1.0, today)
            self.daughter_is_safe = True
            self.news = "You took her home. / 娘を家まで送り届けた。"
        elif place == NAILS:
            var v: List[Float32] = [1, 0, 1, 0, 0]
            _ = self.smith.remember(BOUGHT, v, 0.1, today)
            self.news = "You bought ten nails. / 釘を10本買った。"
        elif place == HAMMER:
            var v: List[Float32] = [1, 0, 0, 1, 0]
            _ = self.smith.remember(BROKE, v, 0.5, today)
            self.hammer_is_broken = True
            self.news = "Crack! You ran away. / バキッ！ 逃げ出した。"
        elif place == INN:
            self.day += NIGHTS
            self.news = "10 days went by. / 10日が過ぎた。"

    def smith_says(self) raises -> Tuple[String, String]:
        """His first words, in English and Japanese."""
        # Now: this hero walks in, probably to buy something.
        var situation: List[Float32] = [1, 0.2, 0.3, 0, 0]
        var found = self.smith.recall(situation, Float32(self.day))
        if len(found) == 0:
            return ("Welcome. First time here?", "「いらっしゃい。初めて見る顔だな」")
        # A faded memory makes him unsure. That is the "oboro" (hazy) part.
        var clear = found[0].strength >= 0.6
        ref memory = self.smith.memories[found[0].index].text
        if memory == SAVED:
            return (
                "You saved my daughter! I will never forget that.",
                "「娘を助けてくれた人だ！ 一生忘れないよ」",
            )
        if memory == BOUGHT:
            if clear:
                return ("Back already? How were those nails?", "「また来たね。この前の釘、どうだった？」")
            return ("Hmm, have we met?", "「はて、どこかで会ったかな…」")
        if clear:
            return ("YOU! You broke my hammer!", "「お前！ 俺の金槌を壊したやつだな！」")
        return (
            "Strange... your face makes me angry.",
            "「妙だな…あんたの顔を見ると腹が立つ」",
        )


# ---- Drawing ----


def draw_person(screen: Screen, x: Float32, y: Float32, color: Color) raises:
    screen.circle(x, y, HERO_SIZE, color)
    screen.circle(x - 5, y - 3, 2.5, Color.BLACK)
    screen.circle(x + 5, y - 3, 2.5, Color.BLACK)


def draw_house(screen: Screen, x: Float32, y: Float32) raises:
    screen.box(x - 45, y - 70, 90, 18, ROOF)
    screen.box(x - 38, y - 52, 76, 44, WOOD)


def draw_village(mut screen: Screen, game: Game) raises:
    draw_house(screen, 520, 130)
    draw_house(screen, 110, 330)
    for i in range(6):  # the forest
        screen.circle(30 + Float32(i % 3) * 55, 45 + Float32(i // 3) * 25, 24, Color.GREEN)

    for i in range(len(game.places)):
        if game.is_gone(i):
            continue
        ref place = game.places[i]
        if i == SMITH:
            draw_person(screen, place.x, place.y, Color.GRAY)
        elif i == DAUGHTER:
            draw_person(screen, place.x, place.y, Color(240, 190, 200))
        elif i == NAILS:
            screen.box(place.x - 18, place.y - 14, 36, 28, WOOD)
        elif i == HAMMER:
            screen.box(place.x - 3, place.y - 12, 6, 28, WOOD)
            screen.box(place.x - 14, place.y - 18, 28, 12, Color.GRAY)
        var width = screen.text_width(place.name, 16)
        screen.text(place.name, place.x - width / 2, place.y + 22, 16)

    draw_person(screen, game.hero_x, game.hero_y, Color.ORANGE)


def draw_memories(mut screen: Screen, game: Game) raises:
    screen.box(VILLAGE_WIDTH, 0, WIDTH - VILLAGE_WIDTH, TALK_TOP, PANEL)
    var x = Float32(VILLAGE_WIDTH + 20)
    screen.text(String("Day ", game.day, " / ", game.day, "日目"), x, 16, 22)
    screen.text("In his head / 鍛冶屋の頭の中", x, 52, 18, Color.GRAY)

    # Newest first. Forgotten ones are gone.
    var y = Float32(88)
    for back in range(len(game.smith)):
        var i = len(game.smith) - 1 - back
        var strength = game.smith.strength(i, Float32(game.day))
        if strength < game.smith.forget_below or y > TALK_TOP - 50:
            continue
        # The weaker the memory, the more transparent the letters.
        var faded = Color(255, 255, 255, UInt8(strength * 255))
        screen.text(game.smith.memories[i].text, x, y, 17, faded)
        screen.box(x, y + 26, 260, 5, Color(50, 54, 72))
        screen.box(x, y + 26, 260 * strength, 5, Color.ORANGE)
        y += 44


def draw_talk(mut screen: Screen, game: Game, place: Int) raises:
    screen.box(0, TALK_TOP, WIDTH, HEIGHT - TALK_TOP, Color.BLACK)
    if place == SMITH:
        var words = game.smith_says()
        screen.text(words[1], 24, TALK_TOP + 18, 26)
        screen.text(words[0], 24, TALK_TOP + 60, 20, Color.GRAY)
        return
    screen.text(game.news, 24, TALK_TOP + 18, 24)
    if place != NOWHERE:
        screen.text(
            "[Space] " + game.places[place].action,
            24,
            TALK_TOP + 60,
            20,
            Color.ORANGE,
        )


def main() raises:
    var screen = Screen(WIDTH, HEIGHT, "Oboro Engine - the blacksmith")
    var game = Game()
    while screen.is_open():
        var right = Float32(0)
        var down = Float32(0)
        if screen.is_down(Key.RIGHT) or screen.is_down(Key.D):
            right += 1
        if screen.is_down(Key.LEFT) or screen.is_down(Key.A):
            right -= 1
        if screen.is_down(Key.DOWN) or screen.is_down(Key.S):
            down += 1
        if screen.is_down(Key.UP) or screen.is_down(Key.W):
            down -= 1
        game.walk(right, down, screen.seconds())

        var place = game.near()
        if place != NOWHERE and screen.is_pressed(Key.SPACE):
            game.act(place)
            place = game.near()

        screen.begin(GRASS)
        draw_village(screen, game)
        draw_memories(screen, game)
        draw_talk(screen, game, place)
        screen.end()
