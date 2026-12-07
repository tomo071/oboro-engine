# A hero walks toward a cave. The first step of Oboro Engine.

from oboro.math import Vec3


def main():
    var hero = Vec3(0, 0, 0)
    var cave = Vec3(10, 0, 5)
    var speed: Float32 = 2

    print("Hero starts at", hero, "/ cave is at", cave)
    while hero.distance(cave) > speed:
        var step = (cave - hero).normalized() * speed
        hero = hero + step
        print("  walking...", hero, "distance:", hero.distance(cave))
    print("Arrived at the cave!")
