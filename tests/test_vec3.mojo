from std.testing import assert_equal, assert_almost_equal, assert_true

from oboro.math import Vec3


def test_add_sub() raises:
    var a = Vec3(1, 2, 3)
    var b = Vec3(4, 5, 6)
    assert_true(a + b == Vec3(5, 7, 9))
    assert_true(b - a == Vec3(3, 3, 3))


def test_dot() raises:
    assert_equal(Vec3(1, 2, 3).dot(Vec3(4, 5, 6)), 32)


def test_cross() raises:
    # x × y = z
    assert_true(Vec3(1, 0, 0).cross(Vec3(0, 1, 0)) == Vec3(0, 0, 1))


def test_length_and_normalize() raises:
    assert_equal(Vec3(3, 4, 0).length(), 5)
    assert_almost_equal(Vec3(10, 0, 0).normalized().length(), 1)
    assert_true(Vec3.zero().normalized() == Vec3.zero())


def test_distance() raises:
    assert_equal(Vec3(0, 0, 0).distance(Vec3(0, 3, 4)), 5)


def main() raises:
    test_add_sub()
    test_dot()
    test_cross()
    test_length_and_normalize()
    test_distance()
    print("All Vec3 tests passed.")
