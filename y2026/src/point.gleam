import gleam/int
import gleam/list
import gleam/result
import gleam/string

pub type Point {
  Point(x: Int, y: Int)
}

pub const zero = Point(0, 0)

pub fn add(a: Point, b: Point) -> Point {
  Point(a.x + b.x, a.y + b.y)
}

pub fn sub(a: Point, b: Point) -> Point {
  Point(a.x - b.x, a.y - b.y)
}

pub fn mul(p: Point, s: Int) -> Point {
  Point(p.x * s, p.y * s)
}

pub fn div(p: Point, s: Int) -> Point {
  Point(p.x / s, p.y / s)
}

pub fn mod(p: Point, s: Int) -> Point {
  Point(p.x % s, p.y % s)
}

pub fn manhattan_dist(self: Point) -> Int {
  int.absolute_value(self.x) + int.absolute_value(self.y)
}

pub fn parse(s: String) -> Result(Point, Nil) {
  use #(x_str, y_str) <- result.try(
    s
    |> string.trim
    |> string.split_once(","),
  )
  use x <- result.try(
    x_str
    |> string.trim
    |> int.parse,
  )
  use y <- result.try(
    y_str
    |> string.trim
    |> int.parse,
  )
  Ok(Point(x, y))
}

pub fn range(a: Point, b: Point) -> List(Point) {
  let min = Point(int.min(a.x, b.x), int.min(a.y, b.y))
  let max = Point(int.max(a.x, b.x), int.max(a.y, b.y))
  int.range(min.x, max.x, [], fn(acc, x) {
    let col = int.range(min.y, max.y, [], fn(acc, y) { [Point(x, y), ..acc] })
    list.append(acc, col)
  })
}
