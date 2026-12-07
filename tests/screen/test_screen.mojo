# Opens a small window and checks what was really drawn.
#
#   docker compose run --rm screen xvfb-run -a mojo run -I src tests/screen/test_screen.mojo

from std.testing import assert_equal, assert_false, assert_raises, assert_true

from oboro_screen import Color, Key, Screen

comptime PICTURE = "/tmp/oboro_test_picture.png"


def count_ink(screen: Screen, x: Int, y: Int, width: Int, height: Int) raises -> Int:
    """How many points in this area are not black."""
    var ink = 0
    for py in range(y, y + height, 2):
        for px in range(x, x + width, 2):
            if screen.color_at(px, py) != Color.BLACK:
                ink += 1
    return ink


def test_shapes(mut screen: Screen) raises:
    screen.begin(Color.NIGHT)
    screen.circle(50, 40, 10, Color.ORANGE)
    screen.box(100, 20, 30, 10, Color.GREEN)
    assert_true(screen.color_at(50, 40) == Color.ORANGE)
    assert_true(screen.color_at(50, 55) == Color.NIGHT)
    # x and y, width and height are not mixed up
    assert_true(screen.color_at(101, 21) == Color.GREEN)
    assert_true(screen.color_at(128, 28) == Color.GREEN)
    assert_true(screen.color_at(99, 25) == Color.NIGHT)
    assert_true(screen.color_at(110, 33) == Color.NIGHT)
    screen.end()


def test_later_is_on_top(mut screen: Screen) raises:
    screen.begin()
    screen.box(0, 0, 50, 50, Color.RED)
    screen.box(0, 0, 50, 50, Color.BLUE)
    assert_true(screen.color_at(25, 25) == Color.BLUE)
    screen.end()


def test_picture(mut screen: Screen) raises:
    screen.begin(Color.BLUE)
    screen.box(0, 0, 160, 120, Color.RED)  # the left half
    screen.save(PICTURE)
    screen.end()

    var picture = screen.load(PICTURE)
    assert_equal(Int(picture.width), 320)
    assert_equal(Int(picture.height), 240)
    screen.begin()
    screen.picture(picture, 10, 20, scale=0.5)
    assert_true(screen.color_at(8, 40) == Color.BLACK)
    assert_true(screen.color_at(20, 40) == Color.RED)
    assert_true(screen.color_at(160, 40) == Color.BLUE)
    screen.end()


def test_text(mut screen: Screen) raises:
    screen.begin()
    screen.text("Hello", 0, 0, size=20)
    assert_true(count_ink(screen, 0, 0, 60, 20) > 10)
    screen.end()


def test_new_kanji_keep_earlier_text(mut screen: Screen) raises:
    screen.begin()
    screen.text("朧", 0, 0, size=40)
    # These kanji are new, so the font is loaded again in the middle of a frame.
    screen.text("鍛冶屋", 0, 60, size=40)
    assert_true(count_ink(screen, 0, 0, 40, 40) > 40)
    assert_true(count_ink(screen, 80, 60, 40, 40) > 40)
    screen.end()

    # "朧" is not just "?": the two look different.
    screen.begin()
    screen.text("朧", 0, 0, size=40)
    screen.text("?", 0, 60, size=40)
    assert_true(
        count_ink(screen, 0, 0, 40, 40) > 2 * count_ink(screen, 0, 60, 40, 40)
    )
    screen.end()


def test_text_width(mut screen: Screen) raises:
    var one = screen.text_width("朧", 24)
    assert_true(one > 20 and one < 28)
    assert_true(screen.text_width("朧朧", 24) > one * 1.9)
    assert_true(screen.text_width("朧", 48) > one * 1.9)
    assert_equal(screen.text_width("", 24), 0)


def test_nobody_is_typing(mut screen: Screen) raises:
    assert_true(screen.is_open())
    assert_false(screen.is_down(Key.LEFT))
    assert_false(screen.is_pressed(Key.SPACE))
    assert_true(screen.seconds() >= 0 and screen.seconds() <= 0.1)


def test_mistakes(mut screen: Screen) raises:
    with assert_raises(contains="file not found"):
        _ = screen.load("no_such_file.png")
    with assert_raises(contains="cannot read this picture"):
        _ = screen.load("README.md")
    with assert_raises(contains="only one window"):
        _ = Screen(100, 100, "second")
    with assert_raises(contains="font file not found"):
        _ = Screen(100, 100, "no font", font="no_such_font.ttf")
    with assert_raises(contains="must be above 0"):
        _ = Screen(0, 100, "flat")


def main() raises:
    var screen = Screen(320, 240, "test", fps=0)
    test_shapes(screen)
    test_later_is_on_top(screen)
    test_picture(screen)
    test_text(screen)
    test_new_kanji_keep_earlier_text(screen)
    test_text_width(screen)
    test_nobody_is_typing(screen)
    test_mistakes(screen)
    assert_true(screen.is_open())  # the failed second window closed nothing
    _ = screen^

    # After closing, a new one can be opened. A bad font is reported.
    with assert_raises(contains="cannot read this font"):
        _ = Screen(100, 100, "bad font", font="README.md")
    var again = Screen(100, 100, "again")
    assert_true(again.is_open())
    print("All screen tests passed.")
