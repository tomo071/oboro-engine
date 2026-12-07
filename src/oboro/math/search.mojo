"""Find the vectors that are closest to a question.

"Which memories look like what is happening now?"
"Which unknown skill fits this battle?"
Both are the same search.
"""

from .similarity import cosine_similarity


struct Match(Copyable, Movable, Writable):
    """One search result: which vector it was, and how similar it is."""

    var index: Int
    var score: Float32

    def __init__(out self, index: Int, score: Float32):
        self.index = index
        self.score = score

    def write_to(self, mut writer: Some[Writer]):
        writer.write("Match(index=", self.index, ", score=", self.score, ")")


struct VectorStore(Copyable, Movable, Sized):
    """Many vectors of the same size, kept side by side in one long list.

    Keeping them together is friendly to the CPU cache, so checking every
    vector is fast enough for the number of memories a game usually has.
    """

    var dim: Int
    var data: List[Float32]

    def __init__(out self, dim: Int) raises:
        """Create an empty store. `dim` is the size of every vector."""
        if dim <= 0:
            raise Error("VectorStore: dim must be 1 or more, got ", dim)
        self.dim = dim
        self.data = List[Float32]()

    def __len__(self) -> Int:
        """How many vectors are stored."""
        return len(self.data) // self.dim

    def add(mut self, vector: Span[mut=False, Float32, _]) raises -> Int:
        """Copy a vector into the store and return its index (0, 1, 2, ...)."""
        self._check_size(len(vector))
        for value in vector:
            self.data.append(value)
        return len(self) - 1

    def vector(self, index: Int) raises -> Span[Float32, origin_of(self.data)]:
        """Look at one stored vector without copying it."""
        if index < 0 or index >= len(self):
            raise Error(
                "VectorStore: no vector ", index, ", only ", len(self), " stored"
            )
        var start = index * self.dim
        return Span(self.data)[start : start + self.dim]

    def search(
        self, query: Span[mut=False, Float32, _], k: Int
    ) raises -> List[Match]:
        """Return the `k` most similar vectors, best first.

        If fewer than `k` vectors are stored, all of them are returned.
        If two scores are the same, the one added earlier comes first.
        """
        self._check_size(len(query))
        var best = List[Match]()
        if k <= 0:
            return best^

        var all = Span(self.data)
        for i in range(len(self)):
            var start = i * self.dim
            var score = cosine_similarity(query, all[start : start + self.dim])
            if len(best) == k:
                if score <= best[k - 1].score:
                    continue
                _ = best.pop()

            # `best` is always sorted, so slide the new one into its place.
            var place = len(best)
            while place > 0 and score > best[place - 1].score:
                place -= 1
            best.insert(place, Match(i, score))
        return best^

    def _check_size(self, size: Int) raises:
        if size != self.dim:
            raise Error(
                "VectorStore: expected ", self.dim, " numbers, got ", size
            )
