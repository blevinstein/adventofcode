import aoc
import gleam/dict.{type Dict}
import gleam/int
import gleam/io
import gleam/list
import gleam/order
import gleam/string
import point.{type Point, Point}

pub type Grid(t) =
  Dict(Point, t)

pub fn parse(str: String) -> Grid(String) {
  str
  |> string.trim
  |> string.split("\n")
  |> list.index_map(fn(line, y) {
    line
    |> string.to_graphemes
    |> list.index_map(fn(char, x) { #(Point(x, y), char) })
  })
  |> list.flatten
  |> dict.from_list
}

pub fn print(grid: Grid(String)) {
  let xs = grid |> dict.keys |> list.map(fn(p) { p.x })
  let ys = grid |> dict.keys |> list.map(fn(p) { p.y })
  let max_x = list.max(xs, int.compare) |> aoc.or_die
  let max_y = list.max(ys, int.compare) |> aoc.or_die
  let min_x = list.max(xs, order.reverse(int.compare)) |> aoc.or_die
  let min_y = list.max(ys, order.reverse(int.compare)) |> aoc.or_die

  int.range(min_y, max_y + 1, Nil, fn(_, y) {
    int.range(min_x, max_x + 1, Nil, fn(_, x) {
      io.print(case dict.get(grid, Point(x, y)) {
        Ok(c) -> c
        Error(_) -> " "
      })
    })
    io.println("")
  })
  io.println("")
}
