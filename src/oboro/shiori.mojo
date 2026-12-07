"""Shiori 栞: memories that fade, and the ones that never do.

Every memory has a strength that starts at 1 and slowly fades with time.
How far it can fade depends on its importance:

    strength = importance + (1 - importance) * freshness

- "Bought ten nails" (importance 0.1) is almost gone after a while.
- "Saved my daughter" (importance 1.0) never fades.

Remembering also needs a trigger, so a memory comes to mind when it is
both strong and close to what is happening now:

    score = relevance * strength
"""

from .math import VectorStore


struct Memory(Copyable, Movable):
    """One thing that happened."""

    var text: String
    var importance: Float32
    """From 0 (everyday stuff) to 1 (never forget)."""
    var day: Float32
    """When it happened, in game days."""

    def __init__(out self, var text: String, importance: Float32, day: Float32):
        self.text = text^
        self.importance = importance
        self.day = day


struct Recall(Copyable, Movable):
    """One memory that came to mind."""

    var index: Int
    var relevance: Float32
    """How close it is to what is happening now."""
    var strength: Float32
    """How clear it still is. Use it to choose sure or unsure words."""
    var score: Float32

    def __init__(out self, index: Int, relevance: Float32, strength: Float32):
        self.index = index
        self.relevance = relevance
        self.strength = strength
        self.score = relevance * strength


struct MemoryBook(Copyable, Movable, Sized):
    """Everything one NPC remembers."""

    var memories: List[Memory]
    var vectors: VectorStore
    var half_life: Float32
    """After this many days, half of the freshness is gone."""
    var forget_below: Float32
    """Memories weaker than this no longer come to mind."""
    var min_relevance: Float32
    """Memories less similar than this have nothing to do with it.

    This is not a percentage. The right value depends on how your vectors are
    made, so measure it again when you change the embedding model.
    """

    def __init__(
        out self,
        dim: Int,
        half_life: Float32 = 10,
        forget_below: Float32 = 0.2,
        min_relevance: Float32 = 0.3,
    ) raises:
        if not half_life > 0:
            raise Error("MemoryBook: half_life must be more than 0")
        self.memories = List[Memory]()
        self.vectors = VectorStore(dim)
        self.half_life = half_life
        self.forget_below = forget_below
        self.min_relevance = min_relevance

    def __len__(self) -> Int:
        return len(self.memories)

    def remember(
        mut self,
        text: String,
        vector: Span[mut=False, Float32, _],
        importance: Float32,
        day: Float32,
    ) raises -> Int:
        """Keep a new memory and return its index."""
        if not (importance >= 0 and importance <= 1):
            raise Error(
                "MemoryBook: importance must be 0 to 1, got ", importance
            )
        var index = self.vectors.add(vector)
        self.memories.append(Memory(text, importance, day))
        return index

    def strength(self, index: Int, today: Float32) -> Float32:
        """How clear a memory still is today, from 0 to 1."""
        ref memory = self.memories[index]
        var age = max(today - memory.day, 0)
        var freshness = Float32(0.5) ** (age / self.half_life)
        return memory.importance + (1 - memory.importance) * freshness

    def recall(
        self,
        situation: Span[mut=False, Float32, _],
        today: Float32,
        k: Int = 1,
    ) raises -> List[Recall]:
        """Return up to `k` memories that come to mind now, best first.

        The result is empty if nothing fits, or if it has all been forgotten.
        """
        var best = List[Recall]()
        if k <= 0:
            return best^
        var related = self.vectors.search(situation, len(self))
        for i in range(len(related)):
            if related[i].score < self.min_relevance:
                break  # sorted, so the rest is even less related
            var strength = self.strength(related[i].index, today)
            if strength < self.forget_below:
                continue
            var recall = Recall(related[i].index, related[i].score, strength)
            var place = len(best)
            while place > 0 and recall.score > best[place - 1].score:
                place -= 1
            if place < k:
                best.insert(place, recall^)
                if len(best) > k:
                    _ = best.pop()
        return best^
