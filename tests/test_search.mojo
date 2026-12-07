from std.testing import assert_almost_equal, assert_equal, assert_raises

from oboro.math import VectorStore, cosine_similarity


def made_up(seed: Int, dim: Int) -> List[Float32]:
    """A repeatable "random" vector."""
    var v = List[Float32]()
    var x = seed * 7919 + 13
    for _ in range(dim):
        x = (x * 1103515245 + 12345) % 2147483648
        v.append(Float32(x % 2001) / 1000 - 1)
    return v^


def small_store() raises -> VectorStore:
    var store = VectorStore(2)
    var east: List[Float32] = [1, 0]
    var north: List[Float32] = [0, 1]
    var north_east: List[Float32] = [1, 1]
    var west: List[Float32] = [-1, 0]
    assert_equal(store.add(east), 0)
    assert_equal(store.add(north), 1)
    assert_equal(store.add(north_east), 2)
    assert_equal(store.add(west), 3)
    return store^


def test_best_first() raises:
    var store = small_store()
    assert_equal(len(store), 4)
    var query: List[Float32] = [2, 0.1]
    var found = store.search(query, 3)
    assert_equal(len(found), 3)
    assert_equal(found[0].index, 0)
    assert_equal(found[1].index, 2)
    assert_equal(found[2].index, 1)
    assert_almost_equal(found[0].score, 0.99875, atol=1e-4)


def test_k_limits() raises:
    var store = small_store()
    var query: List[Float32] = [1, 0]
    assert_equal(len(store.search(query, 0)), 0)
    assert_equal(len(store.search(query, -1)), 0)
    assert_equal(len(store.search(query, 100)), 4)
    assert_equal(len(VectorStore(2).search(query, 3)), 0)


def test_ties_keep_order() raises:
    var store = VectorStore(2)
    var v: List[Float32] = [1, 2]
    for _ in range(5):
        _ = store.add(v)
    var found = store.search(v, 3)
    for i in range(3):
        assert_equal(found[i].index, i)


def test_matches_checking_by_hand() raises:
    # Each result must have exactly as many better vectors as its rank.
    comptime DIM = 37
    var store = VectorStore(DIM)
    for i in range(300):
        _ = store.add(made_up(i, DIM))

    for q in range(10):
        var query = made_up(1000 + q, DIM)
        var found = store.search(query, 8)
        assert_equal(len(found), 8)
        for rank in range(8):
            var better = 0
            for i in range(300):
                var score = cosine_similarity(query, made_up(i, DIM))
                if i == found[rank].index:
                    assert_equal(score, found[rank].score)
                if score > found[rank].score:
                    better += 1
            assert_equal(better, rank)


def test_store_keeps_its_own_copy() raises:
    var store = VectorStore(2)
    var v: List[Float32] = [1, 0]
    _ = store.add(v)
    v[0] = -1
    var query: List[Float32] = [1, 0]
    assert_equal(store.search(query, 1)[0].score, 1)


def test_look_at_one_vector() raises:
    var store = small_store()
    var v = store.vector(3)
    assert_equal(len(v), 2)
    assert_equal(v[0], -1)
    assert_equal(v[1], 0)
    with assert_raises(contains="no vector 4"):
        _ = store.vector(4)
    with assert_raises(contains="no vector -1"):
        _ = store.vector(-1)


def test_wrong_size_raises() raises:
    var store = small_store()
    var three: List[Float32] = [1, 2, 3]
    with assert_raises(contains="expected 2 numbers, got 3"):
        _ = store.add(three)
    with assert_raises(contains="expected 2 numbers, got 3"):
        _ = store.search(three, 1)
    with assert_raises(contains="dim must be 1 or more"):
        _ = VectorStore(0)
    assert_equal(len(store), 4)


def main() raises:
    test_best_first()
    test_k_limits()
    test_ties_keep_order()
    test_matches_checking_by_hand()
    test_store_keeps_its_own_copy()
    test_look_at_one_vector()
    test_wrong_size_raises()
    print("All search tests passed.")
