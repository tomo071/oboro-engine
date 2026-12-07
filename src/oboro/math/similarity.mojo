"""How close are two vectors? The heart of memories and skill sparks.

Embeddings are long vectors (often 384 or 768 numbers).
Two embeddings that point the same way have a similar meaning.
"""

from std.math import sqrt

# How many numbers we process at once.
comptime WIDTH = 8


def cosine_similarity(
    a: Span[mut=False, Float32, _], b: Span[mut=False, Float32, _]
) raises -> Float32:
    """Return how similar two vectors are, from -1 (opposite) to 1 (same).

    Only the direction matters, not the length. If one of the vectors is all
    zeros it has no direction, so the result is 0.

    Raises an error if the vectors have different lengths.
    """
    var n = len(a)
    if n != len(b):
        raise Error(
            "cosine_similarity: lengths differ (", n, " and ", len(b), ")"
        )

    var pa = a.unsafe_ptr()
    var pb = b.unsafe_ptr()

    # Wide path: 8 numbers at a time.
    var dot_wide = SIMD[DType.float32, WIDTH](0)
    var aa_wide = SIMD[DType.float32, WIDTH](0)
    var bb_wide = SIMD[DType.float32, WIDTH](0)
    var i = 0
    while i + WIDTH <= n:
        var va = pa.unsafe_load[width=WIDTH](i)
        var vb = pb.unsafe_load[width=WIDTH](i)
        dot_wide += va * vb
        aa_wide += va * va
        bb_wide += vb * vb
        i += WIDTH

    var dot = dot_wide.reduce_add()
    var aa = aa_wide.reduce_add()
    var bb = bb_wide.reduce_add()

    # Leftover: the last few numbers, one by one.
    while i < n:
        dot += a[i] * b[i]
        aa += a[i] * a[i]
        bb += b[i] * b[i]
        i += 1

    if aa == 0 or bb == 0:
        return 0

    # Rounding can give 1.0000001, so keep the result inside [-1, 1].
    return (dot / (sqrt(aa) * sqrt(bb))).clamp(-1, 1)
