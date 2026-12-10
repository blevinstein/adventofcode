import aoc
import direction.{type Direction, Down, Left, Right, Up}
import gleam/bool
import gleam/dict.{type Dict}
import gleam/int
import gleam/io
import gleam/list.{Continue, Stop}
import gleam/option.{type Option, None, Some}
import gleam/order
import gleam/result
import gleam/set
import gleam/string
import grid.{type Grid}
import point.{type Point, Point}

const all_pipes = ["-", "|", "F", "L", "7", "J"]

fn connects_to(d: Direction, c: String) -> Bool {
  list.contains(
    case d {
      Right -> ["-", "F", "L"]
      Down -> ["|", "F", "7"]
      Left -> ["-", "J", "7"]
      Up -> ["|", "J", "L"]
    },
    c,
  )
}

fn score_grid(g: Grid(String)) {
  g
  |> dict.fold(0, fn(score, p, s) {
    score
    + case s {
      "|" -> 2
      "-" -> 3
      "F" -> 5
      "7" -> 7
      "L" -> 11
      "J" -> 13
      _ -> 0
    }
    * { 1 + p.y + p.x * 1000 }
  })
}

fn infer_point(g: Grid(String), p: Point) -> Option(String) {
  case possible_chars(g, p) {
    [] -> panic
    [item] -> Some(item)
    _ -> None
  }
}

fn possible_chars(g: Grid(String), p: Point) -> List(String) {
  // "connects to left" = if character on the left connects to the right
  let connects_to_side: Dict(Direction, Option(Bool)) =
    direction.all
    |> list.map(fn(d) {
      let neighbor = point.add(p, direction.unit(d))
      #(d, case dict.get(g, neighbor) {
        Error(_) | Ok("#") -> Some(False)
        // off the grid or obstructed
        Ok(".") -> None
        // unassigned
        Ok(c) -> Some(connects_to(direction.reverse(d), c))
      })
    })
    |> dict.from_list

  all_pipes
  |> list.filter(fn(pipe) {
    direction.all
    |> list.fold(True, fn(ok, d) {
      case
        connects_to_side |> dict.get(d) |> result.unwrap(None),
        connects_to(d, pipe)
      {
        Some(True), False -> False
        Some(False), True -> False
        _, _ -> ok
      }
    })
  })
}

fn find_connected_segments(g: Grid(String)) -> List(#(Point, Point)) {
  let #(segments, _visited) =
    dict.fold(g, #([], set.new()), fn(acc, grid_point, s) {
      let #(segments, visited) = acc
      use <- bool.guard(
        set.contains(visited, grid_point) || s == "." || s == "#",
        acc,
      )
      let #(end_points, visited) =
        aoc.dfs(
          grid_point,
          fn(p) {
            direction.all
            |> list.filter_map(fn(d) {
              use self_char <- result.try(dict.get(g, p))
              case connects_to(d, self_char) {
                True -> Ok(point.add(p, direction.unit(d)))
                False -> Error(Nil)
              }
            })
          },
          #([], visited),
          fn(acc, p, _) {
            let #(end_points, visited) = acc
            let visited = set.insert(visited, p)
            let assert Ok(p_char) = dict.get(g, p)
            case p_char {
              "." -> aoc.StopBranch(#([p, ..end_points], visited))
              _ -> aoc.Continue(#(end_points, visited))
            }
          },
          False,
        )
      let assert [a, b] = end_points
      #([#(a, b), ..segments], visited)
    })
  segments
}

fn update_connected_segments(
  g: Grid(String),
  segments: List(#(Point, Point)),
  new_point: Point,
  new_char: String,
) -> Result(List(#(Point, Point)), Nil) {
  let #(relevant_segments, irrelevant_segments) =
    list.partition(segments, fn(segment) {
      segment.0 == new_point || segment.1 == new_point
    })
  case relevant_segments {
    [a_seg, b_seg] -> {
      let a_point = case a_seg.0 == new_point {
        True -> a_seg.1
        False -> a_seg.0
      }
      let b_point = case b_seg.0 == new_point {
        True -> b_seg.1
        False -> b_seg.0
      }
      use <- bool.guard(
        a_point == b_point && list.length(segments) > 2,
        Error(Nil),
      )
      Ok([#(a_point, b_point), ..irrelevant_segments])
    }
    [a_seg] -> {
      use <- bool.guard(a_seg.0 == a_seg.1, case list.length(segments) > 1 {
        True -> Error(Nil)
        False -> Ok([])
      })
      let a_point = case a_seg.0 == new_point {
        True -> a_seg.1
        False -> a_seg.0
      }
      let assert [b_point] =
        direction.all
        |> list.filter_map(fn(d) {
          use <- bool.guard(!connects_to(d, new_char), Error(Nil))
          let candidate_point = point.add(new_point, direction.unit(d))
          case dict.get(g, candidate_point) {
            Ok(".") -> Ok(candidate_point)
            _ -> Error(Nil)
          }
        })
      Ok([#(a_point, b_point), ..irrelevant_segments])
    }
    [] -> {
      let assert [a_point, b_point] =
        direction.all
        |> list.filter_map(fn(d) {
          use <- bool.guard(!connects_to(d, new_char), Error(Nil))
          Ok(point.add(new_point, direction.unit(d)))
        })
      Ok([#(a_point, b_point), ..irrelevant_segments])
    }
    _ -> panic
  }
}

pub fn main() -> Nil {
  let input: Grid(String) =
    aoc.read_input()
    |> string.trim
    |> string.split("\n")
    |> list.index_map(fn(line, y) {
      line
      |> string.to_graphemes
      |> list.index_map(fn(char, x) { #(Point(x, y), char) })
    })
    |> list.flatten
    |> dict.from_list

  // part one
  let filled_grid: Grid(String) =
    aoc.loop(input, fn(g, _) {
      let #(done, g) =
        dict.fold(g, #(True, g), fn(acc, pt, val) {
          let #(done, g) = acc
          case val {
            "." -> {
              case infer_point(g, pt) {
                Some(new_val) -> #(False, dict.insert(g, pt, new_val))
                None -> #(done, g)
              }
            }
            _ -> #(done, g)
          }
        })
      case done {
        True -> Stop(g)
        False -> Continue(g)
      }
    })

  grid.print_grid(input)
  io.println("***")
  grid.print_grid(filled_grid)
  io.println(int.to_string(score_grid(filled_grid)))

  // part two

  // keep a mapping of segment-ending points which must not be connected
  let connected_segments = find_connected_segments(filled_grid)
  //echo connected_segments
  let unknowns: List(Point) =
    filled_grid
    |> dict.to_list
    |> list.filter_map(fn(entry) {
      let #(p, c) = entry
      case c {
        "." -> Ok(p)
        _ -> Error(Nil)
      }
    })
    |> list.sort(fn(a, b) {
      order.break_tie(int.compare(a.y, b.y), int.compare(a.x, b.x))
    })

  let assert Some(completed_grid) =
    aoc.dfs(
      #(filled_grid, connected_segments, unknowns),
      fn(state) {
        let #(g, connected_segments, unknowns) = state
        let assert [unknown_point, ..unknowns] = unknowns
        possible_chars(g, unknown_point)
        |> list.filter_map(fn(possible_char) {
          use connected_segments <- result.try(update_connected_segments(
            g,
            connected_segments,
            unknown_point,
            possible_char,
          ))
          Ok(#(
            dict.insert(g, unknown_point, possible_char),
            connected_segments,
            unknowns,
          ))
        })
      },
      None,
      fn(_, state, _) {
        let #(g, _, _unknowns) = state
        // detect if an impossible char is needed, e.g. one with more or less than two connections
        let impossible_square =
          g
          |> dict.to_list
          |> list.any(fn(entry) {
            let #(p, s) = entry
            s == "." && { possible_chars(g, p) |> list.is_empty }
          })
        use <- bool.guard(impossible_square, aoc.StopBranch(None))

        //echo list.length(unknowns)

        case g |> dict.to_list |> list.find(fn(entry) { entry.1 == "." }) {
          Error(_) -> aoc.StopAll(Some(g))
          Ok(_) -> aoc.Continue(None)
        }
      },
      False,
    )
  io.println("***")
  grid.print_grid(completed_grid)
  io.println(int.to_string(score_grid(completed_grid)))

  Nil
}
