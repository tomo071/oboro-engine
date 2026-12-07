# The blacksmith's shop: what you do becomes his memory 🔨💰
# 鍛冶屋の店：あなたの行動が、そのまま彼の記憶になる
#
#   mojo run -I src examples/blacksmith_shop.mojo
#
# Two kinds of data live side by side:
#   Facts    (gold, items)          -> always exact
#   Memories (in the smith's head)  -> fade with time
# His memories decide the price, and which choices you can see.

from oboro.shiori import MemoryBook

comptime SWORD_PRICE = 150
comptime DAYS_PER_TRIP = 10


# ---- Things that can happen. Each one becomes a memory. ----

comptime NAILS = 0
comptime HAGGLE = 1
comptime SORRY = 2
comptime ORE = 3
comptime DAUGHTER = 4


struct Event(Copyable, Movable):
    var text: String
    var importance: Float32
    """How long he remembers it."""
    var feeling: Float32
    """How he feels about it, from -1 (angry) to 1 (thankful)."""
    var vector: List[Float32]
    """Five numbers: this hero, shopping, quarrel, favor, family."""

    def __init__(
        out self,
        text: String,
        importance: Float32,
        feeling: Float32,
        var vector: List[Float32],
    ):
        self.text = text
        self.importance = importance
        self.feeling = feeling
        self.vector = vector^


def all_events() -> List[Event]:
    """Same order as the numbers above."""
    return [
        Event("bought nails / 釘を買ってくれた", 0.1, 0.1, [1, 1, 0, 0, 0]),
        Event("haggled hard / しつこく値切られた", 0.15, -0.5, [1, 0.5, 1, 0, 0]),
        Event("said sorry / 謝ってくれた", 0.15, 0.4, [1, 0, 0.6, 0.6, 0]),
        Event("brought me ore / 鉱石を届けてくれた", 0.5, 0.4, [1, 0.2, 0, 1, 0]),
        Event("found my daughter / 娘を見つけてくれた", 1.0, 0.8, [1, 0, 0, 0.8, 1]),
    ]


# ---- The choices a player can see. ----

comptime BUY_NAILS = 0
comptime ASK_DISCOUNT = 1
comptime APOLOGIZE = 2
comptime BRING_ORE = 3
comptime SEARCH_DAUGHTER = 4
comptime TALK_FOREST = 5
comptime BUY_SWORD = 6
comptime TRAVEL = 7
comptime LEAVE = 8


struct Game(Movable):
    # Facts: the game never forgets these.
    var day: Int
    var gold: Int
    var nails: Int
    var has_sword: Bool
    var ore_done: Bool
    var daughter_found: Bool
    var gift: Int
    """Gold off, as thanks for the forest. Only once."""
    var deal: Int
    """Gold off that you haggled for. Only until you leave the shop."""
    var over: Bool

    # Memories: what the blacksmith has in his head.
    var events: List[Event]
    var book: MemoryBook
    var kinds: List[Int]
    """Which event each memory is about."""

    def __init__(out self) raises:
        self.day = 1
        self.gold = 60
        self.nails = 0
        self.has_sword = False
        self.ore_done = False
        self.daughter_found = False
        self.gift = 0
        self.deal = 0
        self.over = False
        self.events = all_events()
        self.book = MemoryBook(dim=5)
        self.kinds = List[Int]()

    def happened(mut self, kind: Int) raises:
        """The one line that turns an action into a memory."""
        ref event = self.events[kind]
        _ = self.book.remember(
            event.text, event.vector, event.importance, Float32(self.day)
        )
        self.kinds.append(kind)

    def strength_of(self, kind: Int) raises -> Float32:
        """How clearly he remembers this kind of event now. 0 = forgotten."""
        var found = self.book.recall(
            self.events[kind].vector, Float32(self.day), k=len(self.book)
        )
        var best: Float32 = 0
        for recall in found:
            if self.kinds[recall.index] == kind:
                best = max(best, recall.strength)
        return best

    def mood(self) raises -> Float32:
        """All his feelings about you. Faded memories count less."""
        var total: Float32 = 0
        for kind in range(len(self.events)):
            total += self.events[kind].feeling * self.strength_of(kind)
        return max(min(total, 1), -1)

    def price(self) raises -> Int:
        var price = SWORD_PRICE - Int(50 * self.mood())
        return price - self.gift - self.deal

    def choices(self) raises -> List[Int]:
        """What the player can do now. Some depend on his memory."""
        var list: List[Int] = [BUY_NAILS]
        if self.deal == 0:
            list.append(ASK_DISCOUNT)
        # He can only forgive what he still remembers.
        if self.strength_of(HAGGLE) > self.strength_of(SORRY):
            list.append(APOLOGIZE)
        if not self.ore_done:
            list.append(BRING_ORE)
        if self.day > DAYS_PER_TRIP and not self.daughter_found:
            list.append(SEARCH_DAUGHTER)
        if self.gift == 0 and self.strength_of(DAUGHTER) > 0:
            list.append(TALK_FOREST)
        list.append(BUY_SWORD)
        list.append(TRAVEL)
        list.append(LEAVE)
        return list^

    def label(self, choice: Int) raises -> String:
        if choice == BUY_NAILS:
            return "Buy nails / 釘を買う (5 G)"
        if choice == ASK_DISCOUNT:
            return "Haggle over the sword / 剣をしつこく値切る"
        if choice == APOLOGIZE:
            return "✨ Say sorry for haggling / 値切ったことを謝る"
        if choice == BRING_ORE:
            return "Bring him the ore he needs / 頼まれた鉱石を届ける"
        if choice == SEARCH_DAUGHTER:
            return "His daughter is missing! Search the forest / 娘が行方不明！森を探す"
        if choice == TALK_FOREST:
            return "✨ Talk about that day in the forest / 森での、あの日の話をする"
        if choice == BUY_SWORD:
            return String("Buy the sword / 剣を買う (", self.price(), " G)")
        if choice == TRAVEL:
            return String(
                "Go on a trip, +30 G / 旅に出て稼ぐ (", DAYS_PER_TRIP, " days / 日)"
            )
        return "Leave / 帰る"

    def do(mut self, choice: Int) raises:
        if choice == BUY_NAILS:
            if self.gold < 5:
                print("  「金が足りないぞ」 You don't have enough gold.")
                return
            self.gold -= 5
            self.nails += 10
            self.happened(NAILS)
            print("  「まいど！」 Thanks!")
        elif choice == ASK_DISCOUNT:
            # Fix today's price first, so his bad mood only costs you later.
            var target = self.price() - 15
            self.happened(HAGGLE)
            self.deal = self.price() - target
            print("  「…ちっ、今日だけだぞ」 Tch... fine, but only today.")
        elif choice == APOLOGIZE:
            self.happened(SORRY)
            print("  「まあ、分かってくれりゃいいさ」 Well, as long as you understand.")
        elif choice == BRING_ORE:
            self.ore_done = True
            self.happened(ORE)
            print("  「助かった！ これで仕事ができる」 You saved me! Now I can work.")
        elif choice == SEARCH_DAUGHTER:
            self.daughter_found = True
            self.happened(DAUGHTER)
            print("  「ああ、無事だったか！ この恩は一生忘れない！」")
            print("   She's safe! I will never forget this!")
        elif choice == TALK_FOREST:
            self.gift = 30
            print("  「忘れるもんか。これは礼だ、30 G 引いとくよ」")
            print("   How could I forget? 30 G off, as my thanks.")
        elif choice == BUY_SWORD:
            var price = self.price()
            if self.gold < price:
                print("  「金が足りないぞ」 You don't have enough gold.")
                return
            self.gold -= price
            self.has_sword = True
            self.over = True
            print("  「大事に使えよ！」 Take good care of it!")
        elif choice == TRAVEL:
            self.day += DAYS_PER_TRIP
            self.gold += 30
            self.deal = 0
            print("  ...", DAYS_PER_TRIP, "days later /", DAYS_PER_TRIP, "日後")
            self.greet()
        else:
            self.over = True
            print("  「また来いよ！」 See you!")

    def greet(self) raises:
        """His first words come from the memory that moves him the most."""
        var top = -1
        var top_weight: Float32 = 0
        for kind in range(len(self.events)):
            var weight = (
                abs(self.events[kind].feeling) * self.strength_of(kind)
            )
            if weight > top_weight:
                top = kind
                top_weight = weight

        if top == -1:
            print("  「いらっしゃい。うちは初めてかい？」 Welcome! First time here?")
        elif top == DAUGHTER:
            print("  「おお、恩人じゃないか！」 My hero! Come in, come in!")
        elif self.strength_of(top) < 0.6:
            if top == HAGGLE:
                print("  「…なんだか、あんたには損をさせられた気がする」")
                print("   ...I feel like I lost money because of you.")
            else:
                print("  「どこかで会ったかな…悪い人じゃなかったはずだ」")
                print("   Have we met? You were a good person, I think...")
        elif top == NAILS:
            print("  「よう、釘の人！」 Hey, it's the nail person!")
        elif top == HAGGLE:
            print("  「…また値切りに来たのか？」 ...Here to haggle again?")
        elif top == SORRY:
            print("  「この前は謝ってくれたな。もう気にするな」")
            print("   You said sorry the other day. Don't worry about it.")
        else:
            print("  「鉱石の時は助かったよ！」 Thanks again for the ore!")

    def show(self, choices: List[Int]) raises:
        print("\n== Day", self.day, "/", self.day, "日目 ==")
        self.show_facts()
        for i in range(len(choices)):
            print("  ", i + 1, ": ", self.label(choices[i]), sep="")

    def show_facts(self):
        print(
            "  Facts / 事実:     ",
            self.gold,
            " G, nails / 釘 ",
            self.nails,
            ", sword / 剣 ",
            "✓" if self.has_sword else "-",
            sep="",
        )

    def show_memories(self) raises:
        print("  Memories / 記憶:")
        for kind in range(len(self.events)):
            if not kind in self.kinds:
                continue
            var strength = self.strength_of(kind)
            var state = "clear / はっきり"
            if strength == 0:
                state = "forgotten / 忘れた"
            elif strength < 0.6:
                state = "hazy / 朧げ"
            print("    ", self.events[kind].text, " ... ", state, sep="")


def main() raises:
    var game = Game()
    print("You want the sword in this shop. / この店の剣が欲しい！")
    print("✨ = you see this because he remembers / 彼が覚えているから出る選択肢")
    game.greet()

    # Used when nobody is at the keyboard (for example in CI).
    var sample: List[Int] = [
        BUY_NAILS, ASK_DISCOUNT, TRAVEL, APOLOGIZE, TRAVEL,
        SEARCH_DAUGHTER, TRAVEL, TRAVEL, TRAVEL, TALK_FOREST, BUY_SWORD,
    ]
    var step = 0
    var use_sample = False
    while not game.over:
        var choices = game.choices()
        game.show(choices)

        var choice = -1
        if not use_sample:
            try:
                var answer = Int(String(input("> ").strip())) - 1
                if 0 <= answer < len(choices):
                    choice = choices[answer]
            except e:
                if "EOF" in String(e):
                    if step > 0:
                        return
                    use_sample = True
                    print("(no keyboard, playing a sample)")
        if use_sample:
            choice = sample[step]
            print("> ", game.label(choice), sep="")
        if choice == -1:
            print("  Please type a number from the list / 番号を選んでください")
            continue
        step += 1
        game.do(choice)

    print("\n== The end / おしまい ==")
    game.show_facts()
    game.show_memories()
