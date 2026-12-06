import aoc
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

  // TODO: unroll with use?
  let part_one =
    int.range(0, height, 0, fn(acc, y) {
      acc
      + int.range(0, width, 0, fn(acc, x) {
        acc
        + case grid_at(grid, x, y) {
          True ->
            int.range(x + 1, width, 0, fn(acc, x2) {
              let y2 = y + { x2 - x }
              acc
              + case
                y2 < height
                && grid_at(grid, x2, y)
                && grid_at(grid, x, y2)
                && grid_at(grid, x2, y2)
              {
                True -> 1
                False -> 0
              }
            })
          False -> 0
        }
      })
    })
  io.println(int.to_string(part_one))

  Nil
}
