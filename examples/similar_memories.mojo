# Which memories come to the blacksmith's mind?
# Real embeddings have hundreds of numbers. Here we use 3 handmade ones:
#   [family, fighting, shopping]

from oboro.math import VectorStore


def main() raises:
    var memories: List[String] = [
        "The hero saved my daughter in the forest.",
        "The hero bought ten iron nails.",
        "The hero fought a wolf near the village.",
    ]
    var vectors: List[List[Float32]] = [
        [0.9, 0.5, 0.0],
        [0.0, 0.1, 0.9],
        [0.1, 0.9, 0.0],
    ]

    var store = VectorStore(dim=3)
    for i in range(len(vectors)):
        _ = store.add(vectors[i])

    var topic: List[Float32] = [1.0, 0.2, 0.0]
    print("You ask the blacksmith about his family...")
    var found = store.search(topic, k=2)
    for i in range(len(found)):
        print("  ", found[i].score, memories[found[i].index])
    print("He remembers:", memories[found[0].index])
