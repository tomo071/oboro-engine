"""Turn text into vectors, so meaning can be compared with numbers.

"How is your daughter?" and "The hero saved my daughter." become vectors that
point in a similar direction, even across languages.

This is the only part of Oboro that needs Python libraries. Use the `ai`
service in Docker: `docker compose run --rm ai ...`
The model is downloaded once (about 165 MB), and then it works offline.
"""

from std.python import Python, PythonObject

# Bekko a8m by hotchpotch: small, multilingual, MIT license.
# https://huggingface.co/hotchpotch/bekko-embedding-v1-a8m
comptime MODEL = "hotchpotch/bekko-embedding-v1-a8m"
comptime MODEL_VERSION = "c721113d59a1d91b447450324f51c4b3332c924a"
comptime MAX_TOKENS = 512

# Two texts closer than this are usually about the same thing.
# Measured for THIS model with a small set of questions: 24 about the memories
# and 10 unrelated ones. Other models need another value (some give 0.7 or
# more even for unrelated texts), so measure again if you change the model.
comptime RELATED = 0.3


struct Embedder(Movable):
    """A small AI model that turns text into a vector of `DIM` numbers."""

    comptime DIM = 384

    var _np: PythonObject
    var _tokenizer: PythonObject
    var _session: PythonObject

    def __init__(out self) raises:
        """Load the model. This takes about a second, so do it only once."""
        var hub: PythonObject
        var ort: PythonObject
        var tokenizers: PythonObject
        try:
            self._np = Python.import_module("numpy")
            hub = Python.import_module("huggingface_hub")
            ort = Python.import_module("onnxruntime")
            tokenizers = Python.import_module("tokenizers")
        except e:
            raise Error(
                "oboro_ai needs extra Python libraries. Please use",
                " `docker compose run --rm ai ...` or",
                " `pip install -r requirements-ai.txt` (",
                e,
                ")",
            )
        self._tokenizer = tokenizers.Tokenizer.from_file(
            _download(hub, "tokenizer.json")
        )
        self._tokenizer.enable_truncation(MAX_TOKENS)
        self._session = ort.InferenceSession(_download(hub, "onnx/model.onnx"))

    def embed(self, text: String) raises -> List[Float32]:
        """Turn one text into a vector. Very long texts are cut off."""
        var ids = self._np.array(
            Python.list(self._tokenizer.encode(text).ids),
            dtype=self._np.int64,
        )
        var feed = Python.dict()
        feed["input_ids"] = ids
        feed["attention_mask"] = self._np.ones_like(ids)
        var words = self._session.run(Python.none(), feed)[0][0]

        # One vector per word piece -> their average is the whole sentence.
        var mean = self._np.ascontiguousarray(
            words.mean(0), dtype=self._np.float32
        )
        if Int(py=mean.size) != Self.DIM:
            raise Error("Embedder: unexpected vector size ", String(mean.size))

        var numbers = mean.ctypes.data.unsafe_get_as_pointer[DType.float32]()
        var result = List[Float32](capacity=Self.DIM)
        for i in range(Self.DIM):
            result.append(numbers[unsafe_offset=i])
        _ = mean  # keep the Python array alive until everything is copied
        return result^


def _download(hub: PythonObject, file: String) raises -> PythonObject:
    """Return the local path of a model file, downloading it the first time."""
    return hub.hf_hub_download(MODEL, file, revision=MODEL_VERSION)
