import aoc
import gleam/dict
import gleam/int
import gleam/list
import gleam/result

/// Neighbors function backed by an adjacency list; unlisted states have none.
pub fn graph(edges: List(#(Int, List(Int)))) -> fn(Int) -> List(Int) {
  let adjacency = dict.from_list(edges)
  fn(state) { dict.get(adjacency, state) |> result.unwrap([]) }
}

/// Complete binary tree numbered breadth-first: n has children 2n+1 and 2n+2.
pub fn binary_tree(state: Int) -> List(Int) {
  [2 * state + 1, 2 * state + 2]
}

/// Reducer that records each visited state (newest first) and always continues.
pub fn visit(
  visited: List(Int),
  state: Int,
  _path: List(Int),
) -> #(List(Int), aoc.SearchAction) {
  #([state, ..visited], aoc.Continue)
}

/// Wraps a reducer's action so the given states return `action` instead.
pub fn act_on(
  states: List(Int),
  action: aoc.SearchAction,
) -> fn(List(Int), Int, List(Int)) -> #(List(Int), aoc.SearchAction) {
  fn(visited, state, path) {
    let #(visited, default) = visit(visited, state, path)
    case list.contains(states, state) {
      True -> #(visited, action)
      False -> #(visited, default)
    }
  }
}

/// Wraps `visit` so states at `depth` (path length) are not expanded.
pub fn limit_depth(
  depth: Int,
) -> fn(List(Int), Int, List(Int)) -> #(List(Int), aoc.SearchAction) {
  fn(visited, state, path) {
    let #(visited, _) = visit(visited, state, path)
    case list.length(path) >= depth {
      True -> #(visited, aoc.StopBranch)
      False -> #(visited, aoc.Continue)
    }
  }
}

/// Distinct visited states in ascending order.
pub fn distinct_sorted(visited: List(Int)) -> List(Int) {
  visited |> list.unique |> list.sort(int.compare)
}
