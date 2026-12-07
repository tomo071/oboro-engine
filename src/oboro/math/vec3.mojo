"""3D vector backed by a single SIMD register.

Positions in the world and memories of NPCs are both vectors.
This is the smallest building block of Oboro Engine.
"""

from std.math import sqrt


struct Vec3(Copyable, Movable, Writable):
    """A 3D vector (x, y, z). The 4th lane is padding so it fits SIMD."""

    var data: SIMD[DType.float32, 4]

    def __init__(out self, x: Float32, y: Float32, z: Float32):
        self.data = SIMD[DType.float32, 4](x, y, z, 0)

    def __init__(out self, data: SIMD[DType.float32, 4]):
        self.data = data

    @staticmethod
    def zero() -> Self:
        return Self(0, 0, 0)

    def x(self) -> Float32:
        return self.data[0]

    def y(self) -> Float32:
        return self.data[1]

    def z(self) -> Float32:
        return self.data[2]

    def __add__(self, other: Self) -> Self:
        return Self(self.data + other.data)

    def __sub__(self, other: Self) -> Self:
        return Self(self.data - other.data)

    def __mul__(self, s: Float32) -> Self:
        return Self(self.data * s)

    def __eq__(self, other: Self) -> Bool:
        return self.data == other.data

    def dot(self, other: Self) -> Float32:
        return (self.data * other.data).reduce_add()

    def cross(self, other: Self) -> Self:
        # (a.yzx * b.zxy) - (a.zxy * b.yzx)
        var a_yzx = self.data.shuffle[1, 2, 0, 3]()
        var a_zxy = self.data.shuffle[2, 0, 1, 3]()
        var b_yzx = other.data.shuffle[1, 2, 0, 3]()
        var b_zxy = other.data.shuffle[2, 0, 1, 3]()
        return Self(a_yzx * b_zxy - a_zxy * b_yzx)

    def length_sq(self) -> Float32:
        return self.dot(self)

    def length(self) -> Float32:
        return sqrt(self.length_sq())

    def normalized(self) -> Self:
        var len = self.length()
        if len == 0:
            return Self.zero()
        return self * (1 / len)

    def distance(self, other: Self) -> Float32:
        return (self - other).length()

    def write_to(self, mut writer: Some[Writer]):
        writer.write("Vec3(", self.x(), ", ", self.y(), ", ", self.z(), ")")
