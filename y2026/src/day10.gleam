import aoc
import direction
import gleam/dict
import gleam/int
import gleam/list
import gleam/option.{None, Some}
import gleam/result
import gleam/string
import grid.{type Grid}
import point.{type Point}

type Square {
  Path
  Crystal
  Robot
  Shelter
}

fn parse_square(s: String) -> Square {
  case s {
    "." -> Path
    "#" -> Crystal
    "@" -> Robot
    "S" -> Shelter
    _ -> panic
  }
}

fn square_to_string(s: Square) -> String {
  case s {
    Path -> "."
    Crystal -> "#"
    Robot -> "@"
    Shelter -> "S"
  }
}

fn fewest_steps(g: Grid(Square), initial_robots: List(Point)) -> Int {
  initial_robots
  |> list.map(fn(start_position) {
    aoc.bfs(
      start_position,
      fn(curr_position) {
        direction.neighbors(curr_position)
        |> list.filter_map(fn(new_position) {
          let new_square = g |> dict.get(new_position) |> result.unwrap(Crystal)
          case new_square {
            Crystal -> Error(Nil)
            Shelter | Path | Robot -> Ok(new_position)
          }
        })
      },
      None,
      fn(_acc, pos, path) {
        case dict.get(g, pos) {
          Ok(Shelter) -> aoc.StopAll(Some(list.length(path)))
          _ -> aoc.Continue(None)
        }
      },
    )
    |> option.lazy_unwrap(fn() { panic })
  })
  |> int.sum
}

// find whatever shelter is accessible to this robot
fn find_shelter(g: Grid(Square), robot: Point) -> Point {
  aoc.dfs(
    robot,
    fn(curr_position) {
      direction.neighbors(curr_position)
      |> list.filter_map(fn(new_position) {
        let new_square = g |> dict.get(new_position) |> result.unwrap(Crystal)
        case new_square {
          Crystal -> Error(Nil)
          Shelter | Path | Robot -> Ok(new_position)
        }
      })
    },
    None,
    fn(_acc, pos, _path) {
      case dict.get(g, pos) {
        Ok(Shelter) -> aoc.StopAll(Some(pos))
        _ -> aoc.Continue(None)
      }
    },
    False,
  )
  |> option.lazy_unwrap(fn() { panic })
}

fn fewest_steps_broadcast(g: Grid(Square), initial_robots: List(Point)) -> Int {
  let destinations =
    initial_robots
    |> list.map(fn(robot) { find_shelter(g, robot) })
  aoc.astar(
    initial_state: initial_robots,
    neighbors: fn(curr_positions) {
      direction.all
      |> list.map(fn(broadcast_dir) {
        curr_positions
        |> list.map(fn(curr_position) {
          let new_position =
            point.add(direction.unit(broadcast_dir), curr_position)
          let new_square = g |> dict.get(new_position) |> result.unwrap(Crystal)
          case new_square {
            Crystal -> curr_position
            _ -> new_position
          }
        })
      })
    },
    initial_acc: None,
    visit: fn(_acc, robots, path) {
      //echo robots
      //echo list.length(path)
      let done =
        robots
        |> list.all(fn(robot) {
          case dict.get(g, robot) {
            Ok(Shelter) -> True
            _ -> False
          }
        })
      case done {
        True -> aoc.StopAll(Some(list.length(path)))
        _ -> aoc.Continue(None)
      }
    },
    score: fn(robots) {
      list.map2(robots, destinations, fn(r, d) {
        point.sub(r, d) |> point.manhattan_dist()
      })
      |> list.max(int.compare)
      |> result.lazy_unwrap(fn() { panic })
    },
  )
  |> option.lazy_unwrap(fn() { panic })
}

pub fn main() -> Nil {
  let regions: List(#(Grid(Square), List(Point))) =
    aoc.read_input()
    |> string.trim
    |> string.split("\n\n")
    |> list.map(fn(raw_grid) {
      let parsed_grid =
        raw_grid
        |> grid.parse
        |> dict.map_values(fn(_, s) { parse_square(s) })
      // Put robots in a separate list
      let robots =
        parsed_grid
        |> dict.filter(fn(_, s) { s == Robot })
        |> dict.keys
      #(parsed_grid, robots)
    })

  regions
  |> list.each(fn(region) {
    let #(region_grid, _robots) = region
    grid.print(region_grid |> dict.map_values(fn(_, s) { square_to_string(s) }))
  })

  // part 1
  let path_lengths =
    regions
    |> list.map(fn(region) {
      let #(g, robots) = region
      fewest_steps(g, robots)
    })
  echo path_lengths
  echo int.product(path_lengths)

  // part 2
  let new_path_lengths =
    regions
    |> list.map(fn(region) {
      let #(g, robots) = region
      fewest_steps_broadcast(g, robots)
    })
  echo new_path_lengths
  echo int.product(new_path_lengths)

  Nil
}
