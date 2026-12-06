import aoc
import gleam/bool
import gleam/int
import gleam/io
import gleam/list
import gleam/result
import gleam/string
import glearray

fn grid_at(grid: glearray.Array(glearray.Array(t)), x: Int, y: Int) -> t {
  grid
  |> glearray.get(y)
  |> result.lazy_unwrap(fn() { panic })
  |> glearray.get(x)
  |> result.lazy_unwrap(fn() { panic })
}

fn sum_over(from: Int, to: Int, f: fn(Int) -> Int) -> Int {
  int.range(from, to, 0, fn(acc, i) { acc + f(i) })
}

pub fn main() -> Nil {
  let raw_input = aoc.read_input()
  let grid =
    raw_input
    |> string.trim
    |> string.split("\n")
    |> list.map(fn(line) {
      line
      |> string.to_graphemes()
      |> list.map(fn(s) { s == "#" })
      |> glearray.from_list()
    })
    |> glearray.from_list()

  let height =
    grid
    |> glearray.length
  let width =
    grid
    |> glearray.get(0)
    |> result.lazy_unwrap(fn() { panic })
    |> glearray.length

  // part 1

  let part_one = {
    use y <- sum_over(0, height)
    use x <- sum_over(0, width)
    use <- bool.guard(!grid_at(grid, x, y), 0)
    use x2 <- sum_over(x + 1, width)

    let y2 = y + { x2 - x }
    case
      y2 < height
      && grid_at(grid, x2, y)
      && grid_at(grid, x, y2)
      && grid_at(grid, x2, y2)
    {
      True -> 1
      False -> 0
    }
  }
  io.println(int.to_string(part_one))

  // part 2

  let part_two = {
    use y <- sum_over(0, height)
    use x <- sum_over(0, width)
    use <- bool.guard(!grid_at(grid, x, y), 0)
    use x2 <- sum_over(x + 1, width)
    use y2 <- sum_over(y, height)
    use <- bool.guard(y2 >= height || !grid_at(grid, x2, y2), 0)

    let xd = x2 - x
    let yd = y2 - y

    let x3 = x - yd
    let y3 = y + xd

    let x4 = x2 - yd
    let y4 = y2 + xd

    case
      x3 >= 0
      && x3 < width
      && y3 >= 0
      && y3 < height
      && x4 >= 0
      && x4 < width
      && y4 >= 0
      && y4 < height
      && grid_at(grid, x3, y3)
      && grid_at(grid, x4, y4)
    {
      True -> 1
      False -> 0
    }
  }
  io.println(int.to_string(part_two))

  Nil
}
