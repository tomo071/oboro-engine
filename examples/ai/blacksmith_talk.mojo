# Talk to the blacksmith in your own words 🔨💬
# 自分の言葉で鍛冶屋に話しかける（日本語でも English でも OK）
#
#   docker compose run --rm ai mojo run -I src examples/ai/blacksmith_talk.mojo
#
# He finds the memory that is closest in meaning to what you said.
# His lines are still written by hand. No chat AI is used here.

from oboro_ai import RELATED, Embedder
from oboro.shiori import MemoryBook

comptime CLEAR = 0.6


struct Blacksmith(Movable):
    var model: Embedder
    var book: MemoryBook
    var lines: List[String]
    """What he says when he remembers clearly (same order as the memories)."""
    var hazy_lines: List[String]
    var today: Int

    def __init__(out self) raises:
        self.model = Embedder()
        self.book = MemoryBook(dim=Embedder.DIM, min_relevance=RELATED)
        self.lines = List[String]()
        self.hazy_lines = List[String]()
        self.today = 1

    def remember(
        mut self,
        text: String,
        importance: Float32,
        line: String,
        hazy_line: String,
    ) raises:
        _ = self.book.remember(
            text, self.model.embed(text), importance, Float32(self.today)
        )
        self.lines.append(line)
        self.hazy_lines.append(hazy_line)

    def hear(self, words: String) raises:
        """Answer with the memory that comes to mind."""
        var found = self.book.recall(
            self.model.embed(words), today=Float32(self.today)
        )
        if len(found) == 0:
            print("  「うーん、それは知らないな」 Hmm, I don't know about that.")
            return
        ref best = found[0]
        if best.strength >= CLEAR:
            print(" ", self.lines[best.index])
        else:
            print(" ", self.hazy_lines[best.index])
        print(
            "  (思い出した記憶 / memory: ",
            self.book.memories[best.index].text,
            " | 近さ / closeness ",
            best.relevance,
            " | 鮮明さ / strength ",
            best.strength,
            ")",
            sep="",
        )

    def told(mut self, words: String) raises:
        """Remember something the player told him."""
        self.remember(
            words,
            0.15,
            "「前に言ってたな。『" + words + "』って」 You told me that before.",
            "「前に何か聞いたような…すまん、思い出せん」 You told me something once...",
        )
        print("  「ほう、覚えておこう」 I'll remember that.")

    def sleep(mut self, days: Int):
        self.today += days
        print("  ...", days, "日後 / days later (day ", self.today, ")", sep="")


def make_blacksmith() raises -> Blacksmith:
    var smith = Blacksmith()
    smith.remember(
        "勇者が森で娘を助けてくれた。",
        1.0,
        "「森で娘を助けてくれた恩は、一生忘れないよ」 You saved my daughter in the forest!",
        "",  # importance 1.0 never becomes hazy
    )
    smith.remember(
        "勇者が鉄の釘を10本買っていった。",
        0.1,
        "「この前は釘を買ってくれたな」 You bought some nails the other day.",
        "「何か買ってくれたような…」 You bought... something?",
    )
    smith.remember(
        "娘が初めてパンを焼いた。",
        0.4,
        "「娘が初めてパンを焼いたんだ。うまかったぞ」 My daughter baked her first bread!",
        "「娘が何か作ってくれた気がするな…」 I think my daughter made something...",
    )
    smith.remember(
        "北の古い鉱山でミスリルという金属が採れるらしい。",
        0.5,
        "「北の古い鉱山でミスリルが採れるらしい」 They say there is mithril in the old northern mine.",
        "「北のほうで、何か採れると聞いたような…」 Something can be found up north, I think...",
    )
    smith.remember(
        "村の近くに狼の群れが出た。",
        0.3,
        "「村の近くに狼の群れが出た。気をつけな」 A pack of wolves is near the village. Be careful.",
        "「何か危ない話を聞いたような…」 I heard about some danger...",
    )
    return smith^


def act(mut smith: Blacksmith, words: String) raises:
    if words.startswith("/sleep"):
        var days = 0
        try:
            days = Int(words.removeprefix("/sleep").strip())
        except:
            pass
        if days > 0:
            smith.sleep(days)
        else:
            print("  例 / example: /sleep 30")
    elif words.startswith("/tell"):
        var story = String(words.removeprefix("/tell").strip())
        if story:
            smith.told(story)
        else:
            print("  例 / example: /tell 俺は辛い物が好きなんだ")
    else:
        smith.hear(words)


def main() raises:
    print("鍛冶屋を呼んでいます… / Calling the blacksmith...")
    var smith = make_blacksmith()
    print("「いらっしゃい！」 Welcome!\n")
    print("  話しかける / talk      : 娘さんは元気？")
    print("  覚えてもらう / tell him : /tell 俺は辛い物が好きなんだ")
    print("  日を進める / let time go: /sleep 30")
    print("  帰る / leave          : Enter だけ押す / just press Enter\n")

    var talked = False
    while True:
        var words: String
        try:
            words = String(input("> ").strip())
        except:
            if talked:
                return
            break
        talked = True
        if not words:
            print("「また来いよ！」 See you!")
            return
        act(smith, words)

    # Nobody is at the keyboard, so show a short sample.
    print("(no keyboard, showing a sample)")
    var sample: List[String] = [
        "森で何があったか覚えてる？",
        "Do you know where to find mithril?",
        "このあたりに危ない獣はいる？",
        "/tell 俺は辛い物が好きなんだ",
        "俺の好きな食べ物は？",
        "今日はいい天気ですね",
        "/sleep 30",
        "森で何があったか覚えてる？",
        "Do you know where to find mithril?",
        "俺の好きな食べ物は？",
    ]
    for words in sample:
        print("\n>", words)
        act(smith, words)
