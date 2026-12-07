"""Open a window, draw shapes, pictures and text, and read the keyboard.

This part needs Raylib. Use the `screen` service in Docker:
`docker compose run --rm screen ...`

    var screen = Screen(800, 450, "My game")
    while screen.is_open():
        screen.begin(Color.NIGHT)
        screen.circle(400, 225, 40, Color.ORANGE)
        screen.text("こんにちは！", 20, 20)
        screen.end()

(0, 0) is the top left corner. x grows to the right, y grows DOWN.
"""

from std.collections import Set
from std.ffi import OwnedDLHandle, c_float, c_int
from std.os.path import exists

comptime RAYLIB = "libraylib.so.620"  # Raylib 6.2
comptime DEFAULT_FONT = (
    "/usr/share/fonts/opentype/ipaexfont-gothic/ipaexg.ttf"
)
# Letters are painted once at this size, and then scaled when drawn.
comptime FONT_PIXELS = 48


@fieldwise_init
struct Color(Equatable, TrivialRegisterPassable):
    """A color. Each number goes from 0 to 255. `a` = 0 is invisible."""

    comptime WHITE = Self(255, 255, 255)
    comptime BLACK = Self(0, 0, 0)
    comptime NIGHT = Self(24, 28, 44)
    comptime ORANGE = Self(255, 140, 40)
    comptime RED = Self(220, 60, 60)
    comptime GREEN = Self(70, 160, 90)
    comptime BLUE = Self(80, 140, 230)
    comptime GRAY = Self(130, 135, 150)

    var r: UInt8
    var g: UInt8
    var b: UInt8
    var a: UInt8

    def __init__(out self, r: UInt8, g: UInt8, b: UInt8):
        self = Self(r, g, b, 255)


struct Key:
    """Keys for `is_down` and `is_pressed`. Letters are their own code: A = 65."""

    comptime SPACE = 32
    comptime A = 65
    comptime D = 68
    comptime S = 83
    comptime W = 87
    comptime X = 88
    comptime Z = 90
    comptime ENTER = 257
    comptime RIGHT = 262
    comptime LEFT = 263
    comptime DOWN = 264
    comptime UP = 265


# ---- The same structs as in raylib.h. Do not change the order! ----


@fieldwise_init
struct _Vector2(TrivialRegisterPassable):
    var x: c_float
    var y: c_float


@fieldwise_init
struct _Image(TrivialRegisterPassable):
    var data: UInt64  # a C pointer
    var width: c_int
    var height: c_int
    var mipmaps: c_int
    var format: c_int


@fieldwise_init
struct Picture(TrivialRegisterPassable):
    """A picture loaded with `Screen.load`. It lives until the window closes."""

    var id: UInt32
    var width: c_int
    var height: c_int
    var mipmaps: c_int
    var format: c_int


@fieldwise_init
struct _Font(TrivialRegisterPassable):
    var base_size: c_int
    var glyph_count: c_int
    var glyph_padding: c_int
    var texture: Picture
    var recs: UInt64  # a C pointer
    var glyphs: UInt64  # a C pointer


struct Screen(Movable):
    """A window. It closes by itself when `Screen` is no longer used.

    Only one can be open at a time. The Esc key closes it, too.
    """

    var _raylib: OwnedDLHandle
    var _font_file: String
    var _font: _Font
    var _letters: List[c_int]  # every letter the font can draw now
    var _has_letter: Set[Int]

    def __init__(
        out self,
        width: Int,
        height: Int,
        title: String,
        fps: Int = 60,
        font: String = DEFAULT_FONT,
    ) raises:
        """Open a window. `font` is a .ttf or .otf file."""
        if width <= 0 or height <= 0:
            raise Error("Screen: width and height must be above 0")
        if not exists(font):
            raise Error("Screen: font file not found: ", font)
        try:
            self._raylib = OwnedDLHandle(RAYLIB)
        except e:
            raise Error(
                "oboro_screen needs Raylib 6.2. Please use",
                " `docker compose run --rm screen ...` (",
                e,
                ")",
            )
        if self._raylib.get_function[Bool]("IsWindowReady")():
            raise Error("Screen: only one window can be open at a time")

        self._font_file = font
        self._font = _Font(0, 0, 0, Picture(0, 0, 0, 0, 0), 0, 0)
        self._letters = List[c_int]()
        self._has_letter = Set[Int]()

        # Only print errors (5). Raylib usually reports every small step.
        self._raylib.get_function[NoneType]("SetTraceLogLevel")(c_int(5))
        var name = title
        self._raylib.get_function[NoneType]("InitWindow")(
            c_int(width), c_int(height), name.as_c_string_span()
        )
        if not self._raylib.get_function[Bool]("IsWindowReady")():
            raise Error(
                "Screen: could not open a window. Is there a display?",
                " See docs/setup.md, the section about the screen.",
            )
        self._raylib.get_function[NoneType]("SetTargetFPS")(c_int(fps))

        for letter in range(32, 127):  # English letters, numbers, signs
            _ = self._add_letter(letter)
        for letter in range(0x3000, 0x3100):  # 、。「」 ひらがな カタカナ
            _ = self._add_letter(letter)
        self._load_font()

    def __deinit__(deinit self):
        try:
            if self._raylib.get_function[Bool]("IsWindowReady")():
                self._raylib.get_function[NoneType]("CloseWindow")()
        except:
            pass  # nothing left to close

    # ---- Every frame ----

    def is_open(self) raises -> Bool:
        """False once the player closes the window or presses Esc."""
        return not self._raylib.get_function[Bool]("WindowShouldClose")()

    def begin(self, background: Color = Color.BLACK) raises:
        """Start a new frame. Draw after this."""
        self._raylib.get_function[NoneType]("BeginDrawing")()
        self._raylib.get_function[NoneType]("ClearBackground")(background)

    def end(self) raises:
        """Show the frame, and wait until it is time for the next one."""
        self._raylib.get_function[NoneType]("EndDrawing")()

    def seconds(self) raises -> Float32:
        """How long the last frame took. `speed * seconds()` = how far to move.

        At most 0.1, so nobody jumps through a wall after a short freeze.
        """
        var time = self._raylib.get_function[c_float]("GetFrameTime")()
        return min(Float32(time), 0.1)

    # ---- Keyboard ----

    def is_down(self, key: Int) raises -> Bool:
        """True while the key is held. Good for walking."""
        return self._raylib.get_function[Bool]("IsKeyDown")(c_int(key))

    def is_pressed(self, key: Int) raises -> Bool:
        """True only in the frame the key goes down. Good for talking."""
        return self._raylib.get_function[Bool]("IsKeyPressed")(c_int(key))

    # ---- Drawing. Later things are drawn on top of earlier ones. ----

    def circle(self, x: Float32, y: Float32, radius: Float32, color: Color) raises:
        """Draw a circle. (x, y) is its center."""
        self._raylib.get_function[NoneType]("DrawCircleV")(
            _Vector2(x, y), c_float(radius), color
        )

    def box(
        self,
        x: Float32,
        y: Float32,
        width: Float32,
        height: Float32,
        color: Color,
    ) raises:
        """Draw a filled box. (x, y) is its top left corner."""
        self._raylib.get_function[NoneType]("DrawRectangleV")(
            _Vector2(x, y), _Vector2(width, height), color
        )

    def load(self, file: String) raises -> Picture:
        """Load a picture file such as .png. Do this once, not every frame."""
        if not exists(file):
            raise Error("Screen.load: file not found: ", file)
        var path = file
        var picture = self._raylib.get_function[Picture]("LoadTexture")(
            path.as_c_string_span()
        )
        if picture.id == 0:
            raise Error("Screen.load: cannot read this picture: ", file)
        return picture

    def picture(
        self, picture: Picture, x: Float32, y: Float32, scale: Float32 = 1
    ) raises:
        """Draw a picture. (x, y) is its top left corner."""
        self._raylib.get_function[NoneType]("DrawTextureEx")(
            picture, _Vector2(x, y), c_float(0), c_float(scale), Color.WHITE
        )

    def text(
        mut self,
        text: String,
        x: Float32,
        y: Float32,
        size: Float32 = 24,
        color: Color = Color.WHITE,
    ) raises:
        """Draw text, English or Japanese. (x, y) is its top left corner.

        A letter the font does not have is drawn as "?".
        """
        self._learn_letters(text)
        var copy = text
        self._raylib.get_function[NoneType]("DrawTextEx")(
            self._font,
            copy.as_c_string_span(),
            _Vector2(x, y),
            c_float(size),
            c_float(0),
            color,
        )

    def text_width(mut self, text: String, size: Float32 = 24) raises -> Float32:
        """How wide `text` would be. Useful to put it in the center."""
        self._learn_letters(text)
        var copy = text
        return self._raylib.get_function[_Vector2]("MeasureTextEx")(
            self._font, copy.as_c_string_span(), c_float(size), c_float(0)
        ).x

    # ---- Looking at the result ----

    def color_at(self, x: Int, y: Int) raises -> Color:
        """The color drawn at (x, y) so far. Slow: meant for tests.

        Call it between `begin` and `end`.
        """
        self._draw_now()
        var image = self._raylib.get_function[_Image]("LoadImageFromScreen")()
        var color = self._raylib.get_function[Color]("GetImageColor")(
            image, c_int(x), c_int(y)
        )
        self._raylib.get_function[NoneType]("UnloadImage")(image)
        return color

    def save(self, file: String) raises:
        """Save what is drawn so far as a .png. Call it before `end`."""
        self._draw_now()
        var image = self._raylib.get_function[_Image]("LoadImageFromScreen")()
        var path = file
        var ok = self._raylib.get_function[Bool]("ExportImage")(
            image, path.as_c_string_span()
        )
        self._raylib.get_function[NoneType]("UnloadImage")(image)
        if not ok:
            raise Error("Screen.save: could not write ", file)

    # ---- Inside ----

    def _draw_now(self) raises:
        """Raylib collects shapes and draws them together. Don't wait for that."""
        self._raylib.get_function[NoneType]("rlDrawRenderBatchActive")()

    def _add_letter(mut self, letter: Int) -> Bool:
        """Returns False if we had it already."""
        if letter in self._has_letter:
            return False
        self._has_letter.add(letter)
        self._letters.append(c_int(letter))
        return True

    def _learn_letters(mut self, text: String) raises:
        """Japanese has thousands of kanji. Prepare them when they first appear."""
        var found_new = False
        for letter in text.codepoints():
            if self._add_letter(Int(letter.to_u32())):
                found_new = True
        if found_new:
            self._load_font()

    def _load_font(mut self) raises:
        var path = self._font_file
        var font = self._raylib.get_function[_Font]("LoadFontEx")(
            path.as_c_string_span(),
            c_int(FONT_PIXELS),
            self._letters.unsafe_ptr(),
            c_int(len(self._letters)),
        )
        var fallback = self._raylib.get_function[_Font]("GetFontDefault")()
        if font.texture.id == fallback.texture.id:
            raise Error("Screen: cannot read this font: ", self._font_file)
        # 1 = smooth when scaled
        self._raylib.get_function[NoneType]("SetTextureFilter")(
            font.texture, c_int(1)
        )
        if self._font.texture.id != 0:
            self._draw_now()  # earlier text in this frame still needs the old one
            self._raylib.get_function[NoneType]("UnloadFont")(self._font)
        self._font = font
