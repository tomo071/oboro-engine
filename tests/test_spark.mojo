from std.testing import (
    assert_almost_equal,
    assert_equal,
    assert_false,
    assert_raises,
    assert_true,
)

from oboro.spark import SparkBook


def small_book() raises -> SparkBook:
    var book = SparkBook(dim=2, threshold=0.5, max_chance=0.4)
    var slash: List[Float32] = [1, 0]
    var crush: List[Float32] = [0, 1]
    var both: List[Float32] = [1, 1]
    _ = book.add("slash", slash, known=True)
    _ = book.add("crush", crush)
    _ = book.add("both", both)
    return book^


def test_sparks_the_closest_unknown_skill() raises:
    var book = small_book()
    var situation: List[Float32] = [0.1, 1]
    var sparked = book.try_spark(situation, luck=0)
    assert_true(Bool(sparked))
    assert_equal(sparked.value(), 1)
    assert_true(book.known[1])
    assert_false(book.known[2])


def test_known_skills_never_spark_again() raises:
    var book = small_book()
    var situation: List[Float32] = [0.1, 1]
    assert_equal(book.try_spark(situation, luck=0).value(), 1)
    assert_equal(book.try_spark(situation, luck=0).value(), 2)
    assert_false(Bool(book.try_spark(situation, luck=0)))


def test_unlucky_or_unrelated_does_not_spark() raises:
    var book = small_book()
    var crush_time: List[Float32] = [0, 1]
    assert_false(Bool(book.try_spark(crush_time, luck=0.4)))
    var opposite: List[Float32] = [-1, -1]
    assert_false(Bool(book.try_spark(opposite, luck=0)))
    var nothing: List[Float32] = [0, 0]
    assert_false(Bool(book.try_spark(nothing, luck=0)))
    assert_false(book.known[1])
    assert_false(book.known[2])


def test_chance_grows_with_similarity() raises:
    var book = small_book()
    assert_equal(book.chance(-1), 0)
    assert_equal(book.chance(0.5), 0)
    assert_almost_equal(book.chance(0.75), 0.2, atol=1e-6)
    assert_almost_equal(book.chance(1), 0.4, atol=1e-6)


def test_closest_known_skill() raises:
    var book = small_book()
    var situation: List[Float32] = [0.1, 1]
    assert_equal(book.closest(situation, known=True).value().index, 0)
    assert_equal(book.closest(situation, known=False).value().index, 1)
    assert_false(Bool(SparkBook(dim=2).closest(situation, known=True)))


def test_fit() raises:
    var book = small_book()
    var situation: List[Float32] = [0, 3]
    assert_equal(book.fit(0, situation), 0)
    assert_almost_equal(book.fit(1, situation), 1, atol=1e-6)


def test_bad_input_raises() raises:
    with assert_raises(contains="threshold must be below 1"):
        _ = SparkBook(dim=2, threshold=1)
    var book = small_book()
    var three: List[Float32] = [1, 2, 3]
    with assert_raises(contains="expected 2 numbers"):
        _ = book.add("broken", three)
    assert_equal(len(book), 3)
    assert_equal(len(book.known), 3)


def main() raises:
    test_sparks_the_closest_unknown_skill()
    test_known_skills_never_spark_again()
    test_unlucky_or_unrelated_does_not_spark()
    test_chance_grows_with_similarity()
    test_closest_known_skill()
    test_fit()
    test_bad_input_raises()
    print("All spark tests passed.")
