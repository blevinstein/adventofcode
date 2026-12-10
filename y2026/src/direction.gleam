import gleam/list
import point.{type Point, Point}

pub type Direction {
  Right
  Down
  Left
  Up
}

pub const all = [
  Right,
  Down,
  Left,
  Up,
]

pub fn unit(d: Direction) -> Point {
  case d {
    Right -> Point(1, 0)
    Down -> Point(0, 1)
    Left -> Point(-1, 0)
    Up -> Point(0, -1)
  }
}

pub fn reverse(d: Direction) -> Direction {
  case d {
    Right -> Left
    Down -> Up
    Left -> Right
    Up -> Down
  }
}

pub fn neighbors(self: Point) -> List(Point) {
  all
  |> list.map(fn(d) { point.add(self, unit(d)) })
}
