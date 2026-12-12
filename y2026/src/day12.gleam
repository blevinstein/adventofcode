import aoc
import direction
import gleam/bool
import gleam/dict.{type Dict}
import gleam/float
import gleam/int
import gleam/io
import gleam/list
import gleam/result
import gleam/set
import gleam/string
import grid.{type Grid}
import point.{type Point, Point}

type Room {
  Room(id: String, size: Int, recursive: Grid(String), mundane: Grid(Bool))
}

pub fn print(grid_func: fn(Point) -> Result(Bool, e), min: Point, max: Point) {
  int.range(min.y, max.y, Nil, fn(_, y) {
    int.range(min.x, max.x, Nil, fn(_, x) {
      io.print(case grid_func(Point(x, y)) {
        Ok(True) -> "#"
        Ok(False) -> "."
        Error(_) -> "X"
      })
    })
    io.println("")
  })
  io.println("")
}

fn expanded(
  rooms: Dict(String, Room),
  room_size: Int,
  id: String,
  iterations: Int,
  p: Point,
) -> Result(Bool, Nil) {
  let assert Ok(room) = rooms |> dict.get(id)
  case iterations {
    0 -> {
      dict.get(room.mundane, p)
    }
    n if n > 0 -> {
      let assert Ok(grid_size) =
        int.power(room_size, int.to_float(n)) |> result.map(float.round)
      let outer_index = point.div(p, grid_size)
      let inner_index = point.mod(p, grid_size)
      let assert Ok(inner_room_id) = room.recursive |> dict.get(outer_index)
      expanded(rooms, room_size, inner_room_id, n - 1, inner_index)
    }
    _ -> panic as "negative iterations"
  }
}

fn on_edge(p: Point, square_size: Int) {
  p.x == 0 || p.y == 0 || p.x == square_size - 1 || p.y == square_size - 1
}

pub fn main() -> Nil {
  let rooms =
    aoc.read_input()
    |> string.trim
    |> string.split("\n\n\n")
    |> list.map(fn(raw_room) {
      let assert [id_raw, recursive_raw, mundane_raw] =
        string.split(raw_room, "\n\n")
      let id = case id_raw {
        "Room \"" <> rest -> rest |> string.slice(0, 1)
        _ -> panic
      }
      let recursive_grid = grid.parse(recursive_raw)
      let mundane_grid =
        grid.parse(mundane_raw)
        |> dict.map_values(fn(_, s) { s == "#" })
      let room_size = string.split(recursive_raw, "\n") |> list.length
      Room(id, room_size, recursive_grid, mundane_grid)
    })

  //echo rooms

  let room_size = { rooms |> list.first |> aoc.or_die }.size
  echo room_size

  let room_map =
    rooms |> list.map(fn(room) { #(room.id, room) }) |> dict.from_list

  //let iters = 2
  //let grid_size = int.power(room_size, int.to_float(iters + 1)) |> aoc.or_die |> float.round
  //print(expanded(room_map, room_size, "T", iters, _), Point(-1, -1), Point(grid_size + 1, grid_size + 1))

  let mundane_graphs: Dict(String, Dict(Point, Dict(Point, Int))) =
    rooms
    |> list.map(fn(room) {
      let edge_points =
        room.mundane
        |> dict.filter(fn(p, v) { !v && on_edge(p, room_size) })
        |> dict.keys
      let graph =
        edge_points
        |> list.map(fn(edge_point) {
          let costs =
            aoc.djikstra(edge_point, fn(p) {
              direction.neighbors(p)
              |> list.filter_map(fn(neighbor_p) {
                case dict.get(room.mundane, neighbor_p) {
                  Ok(False) -> Ok(#(neighbor_p, 1))
                  _ -> Error(Nil)
                }
              })
            })
            |> dict.filter(fn(p, cost) {
              cost > 0 && list.contains(edge_points, p)
            })
          #(edge_point, costs)
        })
        |> dict.from_list
        |> dict.filter(fn(_, costs) { dict.size(costs) > 0 })
      #(room.id, graph)
    })
    |> dict.from_list

  //echo mundane_graphs
  //  |> list.map(fn (graph) { dict.map_values(graph, fn (n, entry) { list.length(entry) }) })

  let expanded_graph =
    int.range(0, 9, mundane_graphs, fn(prev_graphs, iteration) {
      let assert Ok(grid_size) =
        int.power(room_size, int.to_float(2 + iteration))
        |> result.map(float.round)
      let first_recursive_graphs =
        rooms
        |> list.map(fn(room) {
          let outer_edge_points =
            room.recursive
            |> dict.to_list
            |> list.flat_map(fn(entry) {
              let #(outer_p, id) = entry
              use <- bool.guard(!on_edge(outer_p, room_size), [])
              let inner_graph = dict.get(prev_graphs, id) |> aoc.or_die
              inner_graph
              |> dict.keys
              |> list.filter_map(fn(inner_p) {
                let p =
                  point.add(point.mul(outer_p, grid_size / room_size), inner_p)
                case on_edge(p, grid_size) {
                  True -> Ok(p)
                  False -> Error(Nil)
                }
              })
            })
            |> set.from_list

          let inner_edge_points =
            room.recursive
            |> dict.to_list
            |> list.flat_map(fn(entry) {
              let #(outer_p, id) = entry
              let inner_graph = dict.get(prev_graphs, id) |> aoc.or_die
              inner_graph
              |> dict.keys
              |> list.map(fn(inner_p) {
                point.add(point.mul(outer_p, grid_size / room_size), inner_p)
              })
            })
            |> set.from_list

          let edge_stitching =
            inner_edge_points
            |> set.to_list
            |> list.map(fn(point_a) {
              #(
                point_a,
                list.filter_map(direction.neighbors(point_a), fn(point_b) {
                  case set.contains(inner_edge_points, point_b) {
                    True -> Ok(#(point_b, 1))
                    False -> Error(Nil)
                  }
                }),
              )
            })
            |> dict.from_list

          let graph =
            outer_edge_points
            |> set.to_list
            |> list.map(fn(edge_point) {
              let costs =
                aoc.djikstra(edge_point, fn(p) {
                  // get local neighbors from the inner graph
                  let outer_p = point.div(p, grid_size / room_size)
                  let inner_p = point.mod(p, grid_size / room_size)
                  let inner_id = dict.get(room.recursive, outer_p) |> aoc.or_die
                  let inner_graph =
                    dict.get(prev_graphs, inner_id) |> aoc.or_die
                  let local_neighbors =
                    dict.get(inner_graph, inner_p)
                    |> aoc.or_die
                    |> dict.to_list
                    |> list.map(fn(cost_entry) {
                      let #(target_p, cost) = cost_entry
                      // transform back into the outer coordinate system
                      #(
                        point.add(
                          point.mul(outer_p, grid_size / room_size),
                          target_p,
                        ),
                        cost,
                      )
                    })
                  // get global neighbors from stitching
                  let global_neighbors =
                    dict.get(edge_stitching, p) |> result.unwrap([])
                  list.append(local_neighbors, global_neighbors)
                })
                |> dict.filter(fn(p, cost) {
                  cost > 0 && set.contains(outer_edge_points, p)
                })
              #(edge_point, costs)
            })
            |> dict.from_list
            |> dict.filter(fn(_, costs) { dict.size(costs) > 0 })

          #(room.id, graph)
        })
        |> dict.from_list
    })
  echo expanded_graph

  let full_grid_size = int.power(room_size, 10.0) |> aoc.or_die |> float.round
  let solution =
    expanded_graph
    |> dict.get("T")
    |> aoc.or_die
    |> dict.filter(fn(p, _) { p.x == 0 })
    |> dict.to_list
    |> list.flat_map(fn(entry) {
      let #(_, costs) = entry
      costs
      |> dict.to_list
      |> list.filter(fn(inner_entry) {
        let #(other_p, cost) = inner_entry
        other_p.x == full_grid_size - 1
      })
    })
    |> list.max(fn(a, b) { int.compare(b.1, a.1) })
  echo solution

  Nil
}
