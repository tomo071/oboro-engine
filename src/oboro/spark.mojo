"""Skill Spark 💡: learn a new skill because it fits the moment.

1. Every skill is a vector.
2. The current battle situation is a vector too.
3. The closest skill you don't know yet is the candidate.
4. The closer it is, the better the chance to spark it.

You decide what the numbers in the vectors mean. See `examples/skill_spark.mojo`.
"""

from .math import Match, VectorStore, cosine_similarity


struct SparkBook(Copyable, Movable, Sized):
    """All skills of one character: the known ones and the undiscovered ones."""

    var names: List[String]
    var known: List[Bool]
    var skills: VectorStore
    var threshold: Float32
    """Skills less similar than this never spark."""
    var max_chance: Float32
    """The chance per try when a skill fits perfectly (0 to 1)."""

    def __init__(
        out self,
        dim: Int,
        threshold: Float32 = 0.6,
        max_chance: Float32 = 0.4,
    ) raises:
        if threshold >= 1:
            raise Error("SparkBook: threshold must be below 1")
        self.names = List[String]()
        self.known = List[Bool]()
        self.skills = VectorStore(dim)
        self.threshold = threshold
        self.max_chance = max_chance

    def __len__(self) -> Int:
        return len(self.names)

    def add(
        mut self,
        name: String,
        vector: Span[mut=False, Float32, _],
        known: Bool = False,
    ) raises -> Int:
        """Add a skill and return its index."""
        var index = self.skills.add(vector)
        self.names.append(name)
        self.known.append(known)
        return index

    def closest(
        self, situation: Span[mut=False, Float32, _], known: Bool
    ) raises -> Optional[Match]:
        """Return the best fitting skill among the known (or unknown) ones."""
        var ranking = self.skills.search(situation, len(self))
        for i in range(len(ranking)):
            if self.known[ranking[i].index] == known:
                return ranking[i].copy()
        return None

    def fit(
        self, index: Int, situation: Span[mut=False, Float32, _]
    ) raises -> Float32:
        """How well one skill fits the situation, from -1 to 1."""
        return cosine_similarity(self.skills.vector(index), situation)

    def chance(self, score: Float32) -> Float32:
        """Turn a similarity into a chance: 0 at the threshold, up to `max_chance`."""
        if score <= self.threshold:
            return 0
        return (
            self.max_chance * (score - self.threshold) / (1 - self.threshold)
        )

    def try_spark(
        mut self, situation: Span[mut=False, Float32, _], luck: Float32
    ) raises -> Optional[Int]:
        """Maybe learn a new skill. Returns its index if it sparked.

        `luck` is a random number from 0 to 1, and smaller is luckier. You pass
        it in, so a battle can be replayed and tested.
        """
        var candidate = self.closest(situation, known=False)
        if not candidate:
            return None
        var index = candidate.value().index
        if luck >= self.chance(candidate.value().score):
            return None
        self.known[index] = True
        return index
