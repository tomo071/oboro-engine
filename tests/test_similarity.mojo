from std.math import sqrt
from std.testing import assert_almost_equal, assert_equal, assert_raises, assert_true

from oboro.math import cosine_similarity


def wavy(n: Int, step: Int) -> List[Float32]:
    """A made-up vector with positive and negative numbers."""
    var v = List[Float32]()
    for i in range(n):
        v.append(Float32((i * step) % 11) - 5)
    return v^


def naive(a: List[Float32], b: List[Float32]) -> Float64:
    """The textbook version, one number at a time in Float64."""
    var dot: Float64 = 0
    var aa: Float64 = 0
    var bb: Float64 = 0
    for i in range(len(a)):
        dot += Float64(a[i]) * Float64(b[i])
        aa += Float64(a[i]) * Float64(a[i])
        bb += Float64(b[i]) * Float64(b[i])
    return dot / (sqrt(aa) * sqrt(bb))


def test_same_opposite_perpendicular() raises:
    var a: List[Float32] = [1, 2, 3]
    var minus_a: List[Float32] = [-1, -2, -3]
    var x: List[Float32] = [1, 0]
    var y: List[Float32] = [0, 1]
    assert_almost_equal(cosine_similarity(a, a), 1, atol=1e-6)
    assert_almost_equal(cosine_similarity(a, minus_a), -1, atol=1e-6)
    assert_equal(cosine_similarity(x, y), 0)


def test_only_direction_matters() raises:
    var a: List[Float32] = [1, 2, 3]
    var longer: List[Float32] = [10, 20, 30]
    assert_almost_equal(cosine_similarity(a, longer), 1, atol=1e-6)


def test_zero_and_empty() raises:
    var zero: List[Float32] = [0, 0, 0]
    var a: List[Float32] = [1, 2, 3]
    var empty = List[Float32]()
    assert_equal(cosine_similarity(zero, a), 0)
    assert_equal(cosine_similarity(a, zero), 0)
    assert_equal(cosine_similarity(zero, zero), 0)
    assert_equal(cosine_similarity(empty, empty), 0)


def test_matches_naive_for_many_lengths() raises:
    # Around the SIMD width, and real embedding sizes plus one leftover.
    for n in [2, 7, 8, 9, 15, 16, 17, 384, 385, 768, 769]:
        var a = wavy(n, 3)
        var b = wavy(n, 7)
        var got = Float64(cosine_similarity(a, b))
        assert_almost_equal(got, naive(a, b), atol=1e-5)


def test_leftover_is_counted() raises:
    # Only the very last number is not zero, so it must not be skipped.
    var a = List[Float32](length=385, fill=0)
    var b = List[Float32](length=385, fill=0)
    a[384] = 2
    b[384] = -3
    assert_almost_equal(cosine_similarity(a, b), -1, atol=1e-6)


def test_stays_in_range() raises:
    for n in range(1, 200):
        var a = List[Float32](length=n, fill=0.1)
        var s = cosine_similarity(a, a)
        assert_true(s <= 1)
        assert_almost_equal(s, 1, atol=1e-5)


def test_different_lengths_raise() raises:
    var a: List[Float32] = [1, 2, 3]
    var b: List[Float32] = [1, 2]
    with assert_raises(contains="lengths differ"):
        _ = cosine_similarity(a, b)


def main() raises:
    test_same_opposite_perpendicular()
    test_only_direction_matters()
    test_zero_and_empty()
    test_matches_naive_for_many_lengths()
    test_leftover_is_counted()
    test_stays_in_range()
    test_different_lengths_raise()
    print("All similarity tests passed.")
