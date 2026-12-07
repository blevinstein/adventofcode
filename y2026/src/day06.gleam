import aoc
import gleam/bool
import gleam/dict.{type Dict}
import gleam/int
import gleam/io
import gleam/list
import gleam/option.{type Option, None, Some}
import gleam/result
import gleam/set.{type Set}
import gleam/string
import point.{type Point, Point}

fn dfs_dist(
  graph: Dict(Int, List(Int)),
  start: Int,
  predicate: fn(Int) -> Bool,
) -> Option(Int) {
  aoc.dfs(
    start,
    fn(s) {
      graph
      |> dict.get(s)
      |> result.unwrap([])
    },
    None,
    fn(shortest, s, path) {
      let path_len = list.length(path)
      case shortest, predicate(s) {
        Some(best), _ if path_len >= best -> #(shortest, aoc.StopBranch)
        _, True -> #(Some(path_len), aoc.StopBranch)
        _, False -> #(shortest, aoc.Continue)
      }
    },
    True,
  )
}

fn multiply(p: Point, m: #(Int, Int, Int, Int)) -> Point {
  let #(dxx, dxy, dyx, dyy) = m
  Point(p.x * dxx + p.y * dyx, p.x * dxy + p.y * dyy)
}

// position of a node in grid space, given two adjacent corners at distance
// `grid_side` apart:
//   first_dist = x + y
//   second_dist = y + (grid_side - x)
//   x = (first_dist - second_dist + grid_side) / 2
//   y = (first_dist + second_dist - grid_side) / 2
fn grid_position(
  graph: Dict(Int, List(Int)),
  id: Int,
  first_corner: Int,
  second_corner: Int,
  grid_side: Int,
) -> Point {
  let assert Some(first_dist) = dfs_dist(graph, id, fn(s) { s == first_corner })
  let assert Some(second_dist) =
    dfs_dist(graph, id, fn(s) { s == second_corner })
  Point(
    { first_dist - second_dist + grid_side } / 2,
    { first_dist + second_dist - grid_side } / 2,
  )
}

pub fn main() -> Nil {
  let input: List(#(Int, Int)) =
    aoc.read_input()
    |> string.trim
    |> string.split("\n")
    |> list.flat_map(fn(line) {
      let assert Ok(#(key_str, values_str)) = string.split_once(line, "-")
      let assert Ok(key) = int.parse(key_str)
      let assert Ok(values) =
        values_str
        |> string.split(",")
        |> list.try_map(int.parse)
      list.map(values, fn(v) { #(key, v) })
    })

  let graph: Dict(Int, List(Int)) =
    input
    |> list.fold(dict.new(), fn(acc, kv) {
      let #(k, v) = kv
      acc
      |> dict.upsert(k, fn(current) {
        case current {
          Some(nums) -> [v, ..nums]
          None -> [v]
        }
      })
      |> dict.upsert(v, fn(current) {
        case current {
          Some(nums) -> [k, ..nums]
          None -> [k]
        }
      })
    })

  // part 1

  // find nodes with less than 4 neighbors, these are the edges of the graph
  let edges: Set(Int) =
    graph
    |> dict.to_list
    |> list.filter_map(fn(kv) {
      let #(k, values) = kv
      case list.length(values) {
        4 -> Error("")
        _ -> Ok(k)
      }
    })
    |> set.from_list

  // find the center node by finding the node with the longest distance to the nearest edge
  let edge_dist: Dict(Int, Int) =
    graph
    |> dict.map_values(fn(num, _) {
      let assert Some(distance_to_edge) =
        aoc.dfs(
          num,
          fn(s) {
            graph
            |> dict.get(s)
            |> result.unwrap([])
          },
          None,
          fn(shortest, s, path) {
            let path_len = list.length(path)
            case shortest, set.contains(edges, s) {
              Some(best), _ if path_len >= best -> #(shortest, aoc.StopBranch)
              _, True -> #(Some(path_len), aoc.StopBranch)
              _, False -> #(shortest, aoc.Continue)
            }
          },
          True,
        )
      distance_to_edge
    })
  let assert Ok(#(center, _center_dist)) =
    edge_dist
    |> dict.to_list
    |> list.max(fn(a, b) { int.compare(a.1, b.1) })
  io.println(int.to_string(center))

  // part 2

  // test inputs are smaller so they require different targets
  let test_flag = aoc.check_flag("--test")

  let assigned: Dict(Int, Point) = case test_flag {
    True ->
      dict.from_list([
        #(1, Point(11, 20)),
        #(2, Point(10, 22)),
        #(3, Point(12, 20)),
      ])
    False ->
      dict.from_list([
        #(1, Point(47, 30)),
        #(2, Point(29, 59)),
        #(3, Point(56, 35)),
      ])
  }
  let target: Int = case test_flag {
    True -> 7
    False -> 2026
  }
  let grid_side: Int = case test_flag {
    True -> 2
    False -> 40
  }

  // find nodes with 2 neighbors, these are the corners of the graph
  let corners: List(Int) =
    graph
    |> dict.to_list
    |> list.filter_map(fn(kv) {
      let #(k, values) = kv
      case list.length(values) {
        2 -> Ok(k)
        _ -> Error(Nil)
      }
    })

  // get the distance from the first corner to each other
  let assert Ok(first_corner) = list.first(corners)
  let corner_dist: Dict(Int, Int) =
    aoc.dfs(
      first_corner,
      fn(s) {
        graph
        |> dict.get(s)
        |> result.unwrap([])
      },
      dict.new(),
      fn(dist_map, s, path) {
        let path_len = list.length(path)
        use <- bool.guard(!list.contains(corners, s), #(dist_map, aoc.Continue))
        case dict.get(dist_map, s) {
          Error(_) -> #(dict.insert(dist_map, s, path_len), aoc.Continue)
          Ok(d) if d > path_len -> #(
            dict.insert(dist_map, s, path_len),
            aoc.Continue,
          )
          _ -> #(dist_map, aoc.Continue)
        }
      },
      True,
    )
  let assert Ok(second_corner) =
    corner_dist
    |> dict.to_list
    |> list.find_map(fn(kv) {
      let #(id, dist) = kv
      case dist == grid_side {
        True -> Ok(id)
        False -> Error(Nil)
      }
    })

  let original_pos = grid_position(
    graph,
    _,
    first_corner,
    second_corner,
    grid_side,
  )

  // use the two corners to get the position of each assigned point in grid space
  let assigned_original: Dict(Int, Point) =
    dict.map_values(assigned, fn(id, _) { original_pos(id) })
  let target_original = original_pos(target)

  //echo assigned
  //echo assigned_original

  let p1_original =
    assigned_original
    |> dict.get(1)
    |> result.unwrap(Point(0, 0))
  let p2_original =
    assigned_original
    |> dict.get(2)
    |> result.unwrap(Point(0, 0))
  let diff_original = point.sub(p1_original, p2_original)
  let p1_assigned =
    assigned
    |> dict.get(1)
    |> result.unwrap(Point(0, 0))
  let p2_assigned =
    assigned
    |> dict.get(2)
    |> result.unwrap(Point(0, 0))
  let diff_assigned = point.sub(p1_assigned, p2_assigned)

  // final_pos = initial_pos * [ dxx dxy ] + (tx, ty)
  //                           [ dyx dyy ]
  // d?? are -1, 0, or 1
  let dxx = case
    diff_original.x == diff_assigned.x,
    diff_original.x == -diff_assigned.x
  {
    True, False -> 1
    False, True -> -1
    _, _ -> 0
  }
  let dxy = case
    diff_original.x == diff_assigned.y,
    diff_original.x == -diff_assigned.y
  {
    True, False -> 1
    False, True -> -1
    _, _ -> 0
  }
  let dyx = case
    diff_original.y == diff_assigned.x,
    diff_original.y == -diff_assigned.x
  {
    True, False -> 1
    False, True -> -1
    _, _ -> 0
  }
  let dyy = case
    diff_original.y == diff_assigned.y,
    diff_original.y == -diff_assigned.y
  {
    True, False -> 1
    False, True -> -1
    _, _ -> 0
  }
  let matrix = #(dxx, dxy, dyx, dyy)
  let translation = point.sub(p1_assigned, multiply(p1_original, matrix))

  let assigned_actual =
    dict.map_values(assigned_original, fn(_, original) {
      point.add(translation, multiply(original, matrix))
    })
  let target_actual = point.add(translation, multiply(target_original, matrix))
  echo assigned_actual
  io.println(
    int.to_string(target_actual.x) <> "," <> int.to_string(target_actual.y),
  )

  Nil
}
