from std.python import Python
from std.testing import assert_almost_equal, assert_equal, assert_true

from oboro_ai import Embedder
from oboro.math import cosine_similarity


def test_shape_and_repeatable(model: Embedder) raises:
    var a = model.embed("The hero saved my daughter.")
    assert_equal(len(a), Embedder.DIM)
    assert_almost_equal(
        cosine_similarity(a, model.embed("The hero saved my daughter.")),
        1,
        atol=1e-5,
    )


def test_matches_python(model: Embedder) raises:
    # The copied numbers must be exactly what Python calculated.
    var text = "勇者が森で娘を助けてくれた。"
    var np = Python.import_module("numpy")
    var ids = np.array(
        Python.list(model._tokenizer.encode(text).ids), dtype=np.int64
    )
    var feed = Python.dict()
    feed["input_ids"] = ids
    feed["attention_mask"] = np.ones_like(ids)
    var expected = model._session.run(Python.none(), feed)[0][0].mean(0)
    for _ in range(50):
        var got = model.embed(text)
        for i in range(Embedder.DIM):
            assert_almost_equal(
                Float64(got[i]), Float64(py=expected[i].item()), atol=1e-5
            )


def test_meaning_is_close(model: Embedder) raises:
    var tool = model.embed("勇者が俺の金槌を壊して逃げた。")
    var sorry_ja = model.embed("道具を壊してごめんなさい")
    var sorry_en = model.embed("I'm sorry I broke your tool.")
    var weather = model.embed("今日はいい天気ですね")
    var other = cosine_similarity(tool, weather)
    assert_true(cosine_similarity(tool, sorry_ja) > other + 0.1)
    assert_true(cosine_similarity(tool, sorry_en) > other + 0.1)


def test_strange_text(model: Embedder) raises:
    assert_equal(len(model.embed("")), Embedder.DIM)
    assert_equal(len(model.embed("🔨💡")), Embedder.DIM)
    assert_equal(len(model.embed("long story " * 5000)), Embedder.DIM)


def main() raises:
    var model = Embedder()
    test_shape_and_repeatable(model)
    test_matches_python(model)
    test_meaning_is_close(model)
    test_strange_text(model)
    print("All embed tests passed.")
