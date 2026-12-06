import aoc
import gleam/dict
import gleam/int
import gleam/io
import gleam/list
import gleam/string

// the order of the waypoints on the map
const waypoints = "roygbv"

// the order in which the waypoint instructions should be arranged for maximum travel distance
const template = "rvbgyo"

fn distance_for(input) -> Int {
  let waypoint_map =
    waypoints
    |> string.to_graphemes()
    |> list.index_map(fn(char, idx) { #(char, idx) })
    |> dict.from_list()

  let #(distance, _position) =
    input
    |> list.fold(#(0, 0), fn(acc, new_pos_char) {
      let #(dist, pos) = acc
      let assert Ok(new_pos) = dict.get(waypoint_map, new_pos_char)
      let dist_delta = case new_pos {
        n if n > pos -> n - pos
        n -> n - pos + 6
      }
      #(dist + dist_delta, new_pos)
    })

  distance
}

pub fn main() -> Nil {
  let raw_input = aoc.read_input()
  let input =
    raw_input
    |> string.trim()
    |> string.to_graphemes()

  // part 1

  io.println(int.to_string(distance_for(input)))

  // part 2

  let optimized_map =
    template
    |> string.to_graphemes()
    |> list.index_map(fn(char, idx) { #(char, idx) })
    |> dict.from_list()
  let optimized =
    input
    |> list.sort(fn(a, b) {
      let assert Ok(a_pos) = dict.get(optimized_map, a)
      let assert Ok(b_pos) = dict.get(optimized_map, b)
      int.compare(a_pos, b_pos)
    })
  //io.println(string.inspect(optimized))
  io.println(int.to_string(distance_for(optimized)))

  Nil
}
