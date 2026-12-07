from std.testing import assert_almost_equal, assert_equal, assert_raises

from oboro.shiori import MemoryBook


def blacksmith() raises -> MemoryBook:
    """Numbers: [this hero, family, shopping]."""
    var book = MemoryBook(dim=3, half_life=10, forget_below=0.2)
    var daughter: List[Float32] = [1, 1, 0]
    var nails: List[Float32] = [1, 0, 1]
    _ = book.remember("saved my daughter", daughter, importance=1, day=0)
    _ = book.remember("bought ten nails", nails, importance=0.1, day=0)
    return book^


def test_strength_fades_by_half_life() raises:
    var book = blacksmith()
    assert_almost_equal(book.strength(1, 0), 1, atol=1e-6)
    assert_almost_equal(book.strength(1, 10), 0.55, atol=1e-5)
    assert_almost_equal(book.strength(1, 20), 0.325, atol=1e-5)
    assert_almost_equal(book.strength(1, 10000), 0.1, atol=1e-5)


def test_important_memories_never_fade() raises:
    var book = blacksmith()
    assert_almost_equal(book.strength(0, 10000), 1, atol=1e-6)


def test_future_memories_are_just_fresh() raises:
    var book = blacksmith()
    assert_almost_equal(book.strength(1, -5), 1, atol=1e-6)


def test_time_changes_what_comes_to_mind() raises:
    var book = blacksmith()
    var shopping: List[Float32] = [1, 0, 0.5]
    # The next day, the nails fit a shopping trip best.
    var soon = book.recall(shopping, today=1, k=2)
    assert_equal(len(soon), 2)
    assert_equal(soon[0].index, 1)
    assert_equal(soon[1].index, 0)
    # A month later, the daughter is what he thinks of.
    var later = book.recall(shopping, today=30, k=2)
    assert_equal(len(later), 2)
    assert_equal(later[0].index, 0)
    # Much later, the nails are gone completely.
    var much_later = book.recall(shopping, today=300, k=2)
    assert_equal(len(much_later), 1)
    assert_equal(much_later[0].index, 0)


def test_score_is_relevance_times_strength() raises:
    var book = blacksmith()
    var family: List[Float32] = [1, 1, 0]
    var found = book.recall(family, today=10, k=2)
    assert_almost_equal(found[0].score, 1, atol=1e-5)
    assert_almost_equal(found[1].relevance, 0.5, atol=1e-5)
    assert_almost_equal(found[1].score, 0.5 * 0.55, atol=1e-5)


def test_unrelated_memories_stay_quiet() raises:
    var book = blacksmith()
    var opposite: List[Float32] = [-1, -1, -1]
    assert_equal(len(book.recall(opposite, today=0, k=5)), 0)
    assert_equal(len(MemoryBook(dim=3).recall(opposite, today=0, k=5)), 0)


def test_k_limits() raises:
    var book = blacksmith()
    var hero: List[Float32] = [1, 0, 0]
    assert_equal(len(book.recall(hero, today=0, k=0)), 0)
    assert_equal(len(book.recall(hero, today=0)), 1)
    assert_equal(len(book.recall(hero, today=0, k=50)), 2)


def test_bad_input_raises() raises:
    var book = blacksmith()
    var two: List[Float32] = [1, 2]
    var three: List[Float32] = [1, 2, 3]
    with assert_raises(contains="expected 3 numbers"):
        _ = book.remember("broken", two, importance=0.5, day=0)
    with assert_raises(contains="importance must be 0 to 1"):
        _ = book.remember("too much", three, importance=1.5, day=0)
    with assert_raises(contains="half_life must be more than 0"):
        _ = MemoryBook(dim=3, half_life=0)
    assert_equal(len(book), 2)
    assert_equal(len(book.vectors), 2)


def main() raises:
    test_strength_fades_by_half_life()
    test_important_memories_never_fade()
    test_future_memories_are_just_fresh()
    test_time_changes_what_comes_to_mind()
    test_score_is_relevance_times_strength()
    test_unrelated_memories_stay_quiet()
    test_k_limits()
    test_bad_input_raises()
    print("All shiori tests passed.")
