import gleam/int
import gleam/list

pub type Point {
  Point(x: Int, y: Int)
}

pub fn add(a: Point, b: Point) -> Point {
  Point(a.x + b.x, a.y + b.y)
}

pub fn sub(a: Point, b: Point) -> Point {
  Point(a.x - b.x, a.y - b.y)
}

pub fn manhattan_dist(self: Point) -> Int {
  int.absolute_value(self.x) + int.absolute_value(self.y)
}

pub fn range(a: Point, b: Point) -> List(Point) {
  let min = Point(int.min(a.x, b.x), int.min(a.y, b.y))
  let max = Point(int.max(a.x, b.x), int.max(a.y, b.y))
  int.range(min.x, max.x, [], fn(acc, x) {
    let col = int.range(min.y, max.y, [], fn(acc, y) { [Point(x, y), ..acc] })
    list.append(acc, col)
  })
}
