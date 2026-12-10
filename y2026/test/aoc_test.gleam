import aoc
import gleam/list
import gleam/option.{None, Some}
import search_support.{
  act_on, binary_tree, distinct_sorted, estimates, goal_steps, graph,
  limit_depth, no_estimate, visit,
}

// Tree used by several tests:
//        0
//      /   \
//     1     2
//    / \   / \
//   3   4 5   6

fn tree_to_depth_two(state: Int) -> List(Int) {
  case state < 3 {
    True -> binary_tree(state)
    False -> []
  }
}

pub fn single_state_is_visited_once_test() {
  let visited = aoc.dfs(0, fn(_) { [] }, [], visit, True)
  assert visited == [0]
}

pub fn visits_every_reachable_state_test() {
  let visited = aoc.dfs(0, tree_to_depth_two, [], visit, True)
  assert distinct_sorted(visited) == [0, 1, 2, 3, 4, 5, 6]
}

pub fn initial_acc_is_threaded_through_reducer_test() {
  let total =
    aoc.dfs(
      0,
      tree_to_depth_two,
      100,
      fn(sum, state, _) { aoc.Continue(sum + state) },
      True,
    )
  assert total == 121
}

pub fn path_is_newest_first_and_excludes_current_state_test() {
  let paths =
    aoc.dfs(
      0,
      graph([#(0, [1]), #(1, [2])]),
      [],
      fn(paths, state, path) { aoc.Continue([#(state, path), ..paths]) },
      True,
    )
  assert list.reverse(paths) == [#(0, []), #(1, [0]), #(2, [1, 0])]
}

pub fn stop_branch_skips_only_that_subtree_test() {
  let visited =
    aoc.dfs(0, tree_to_depth_two, [], act_on([1], aoc.StopBranch), True)
  assert distinct_sorted(visited) == [0, 1, 2, 5, 6]
}

pub fn stop_all_ends_the_search_test() {
  let visited =
    aoc.dfs(0, tree_to_depth_two, [], act_on([1], aoc.StopAll), True)
  assert list.first(visited) == Ok(1)
}

pub fn stop_branch_bounds_an_infinite_search_test() {
  let visited = aoc.dfs(0, binary_tree, [], limit_depth(2), True)
  assert distinct_sorted(visited) == [0, 1, 2, 3, 4, 5, 6]
}

pub fn shared_descendant_is_visited_once_test() {
  let diamond = graph([#(0, [1, 2]), #(1, [3]), #(2, [3])])
  let visited = aoc.dfs(0, diamond, [], visit, True)
  assert distinct_sorted(visited) == [0, 1, 2, 3]
  assert list.count(visited, fn(state) { state == 3 }) == 1
}

pub fn cycle_terminates_test() {
  let visited = aoc.dfs(0, graph([#(0, [1]), #(1, [0])]), [], visit, True)
  assert list.reverse(visited) == [0, 1]
}

// 3 is first reached at depth 2 (via 1), where it may not expand, and again
// at depth 1 (directly from 0). The second arrival is shallower, so its
// child 4 must still be found.
pub fn shallower_arrival_is_re_expanded_under_depth_limit_test() {
  let edges = graph([#(0, [1, 3]), #(1, [3]), #(3, [4])])
  let visited = aoc.dfs(0, edges, [], limit_depth(2), True)
  assert distinct_sorted(visited) == [0, 1, 3, 4]
}

// Without depth awareness, a state is expanded only on its first arrival, so
// the shallower arrival at 3 is skipped and 4 is never found.
pub fn state_only_mode_expands_each_state_once_test() {
  let edges = graph([#(0, [1, 3]), #(1, [3]), #(3, [4])])
  let visited = aoc.dfs(0, edges, [], limit_depth(2), False)
  assert distinct_sorted(visited) == [0, 1, 3]
  assert list.count(visited, fn(state) { state == 3 }) == 1
}

pub fn state_only_mode_visits_every_reachable_state_test() {
  let visited = aoc.dfs(0, tree_to_depth_two, [], visit, False)
  assert distinct_sorted(visited) == [0, 1, 2, 3, 4, 5, 6]
}

pub fn bfs_single_state_is_visited_once_test() {
  let visited = aoc.bfs(0, fn(_) { [] }, [], visit)
  assert visited == [0]
}

pub fn bfs_visits_in_breadth_first_order_test() {
  let visited = aoc.bfs(0, tree_to_depth_two, [], visit)
  assert list.reverse(visited) == [0, 1, 2, 3, 4, 5, 6]
}

pub fn bfs_path_is_newest_first_and_excludes_current_state_test() {
  let paths =
    aoc.bfs(0, graph([#(0, [1]), #(1, [2])]), [], fn(paths, state, path) {
      aoc.Continue([#(state, path), ..paths])
    })
  assert list.reverse(paths) == [#(0, []), #(1, [0]), #(2, [1, 0])]
}

pub fn bfs_finds_the_shortest_path_test() {
  let routes = graph([#(0, [1, 4]), #(1, [2]), #(2, [3]), #(3, [5]), #(4, [5])])
  assert aoc.bfs(0, routes, None, goal_steps(5)) == Some(2)
}

pub fn bfs_returns_initial_acc_when_goal_is_unreachable_test() {
  assert aoc.bfs(0, graph([#(0, [1])]), None, goal_steps(9)) == None
}

pub fn bfs_shared_descendant_is_visited_once_test() {
  let diamond = graph([#(0, [1, 2]), #(1, [3]), #(2, [3])])
  let visited = aoc.bfs(0, diamond, [], visit)
  assert distinct_sorted(visited) == [0, 1, 2, 3]
  assert list.count(visited, fn(state) { state == 3 }) == 1
}

pub fn bfs_cycle_terminates_test() {
  let visited = aoc.bfs(0, graph([#(0, [1]), #(1, [0])]), [], visit)
  assert list.reverse(visited) == [0, 1]
}

pub fn bfs_stop_branch_skips_only_that_subtree_test() {
  let visited = aoc.bfs(0, tree_to_depth_two, [], act_on([1], aoc.StopBranch))
  assert distinct_sorted(visited) == [0, 1, 2, 5, 6]
}

pub fn bfs_stop_all_ends_the_search_test() {
  let visited = aoc.bfs(0, tree_to_depth_two, [], act_on([1], aoc.StopAll))
  assert visited == [1, 0]
}

pub fn astar_single_state_is_visited_once_test() {
  let visited = aoc.astar(0, fn(_) { [] }, [], visit, no_estimate)
  assert visited == [0]
}

pub fn astar_with_no_estimate_finds_the_shortest_path_test() {
  let routes = graph([#(0, [1, 4]), #(1, [2]), #(2, [3]), #(3, [5]), #(4, [5])])
  assert aoc.astar(0, routes, None, goal_steps(5), no_estimate) == Some(2)
}

pub fn astar_returns_initial_acc_when_goal_is_unreachable_test() {
  let result =
    aoc.astar(0, graph([#(0, [1])]), None, goal_steps(9), no_estimate)
  assert result == None
}

pub fn astar_estimate_steers_the_search_toward_the_goal_test() {
  let routes = graph([#(0, [1, 2]), #(1, [3]), #(3, [4]), #(2, [4])])
  let remaining = estimates([#(0, 2), #(1, 2), #(2, 1), #(3, 1)])
  let visited = aoc.astar(0, routes, [], act_on([4], aoc.StopAll), remaining)
  assert list.reverse(visited) == [0, 2, 4]
}

// 4 is first reached via 0-1-2-4 (3 steps) because the estimate delays 3,
// which reaches it in 2 steps. The cheaper arrival must be expanded again.
pub fn astar_re_expands_a_state_reached_at_lower_cost_test() {
  let routes =
    graph([
      #(0, [1, 3]),
      #(1, [2]),
      #(2, [4]),
      #(3, [4]),
      #(4, [5]),
      #(5, [6]),
      #(6, [7]),
    ])
  let remaining = estimates([#(3, 4)])
  assert aoc.astar(0, routes, None, goal_steps(7), remaining) == Some(5)
}

pub fn astar_shared_descendant_is_visited_once_test() {
  let diamond = graph([#(0, [1, 2]), #(1, [3]), #(2, [3])])
  let visited = aoc.astar(0, diamond, [], visit, no_estimate)
  assert distinct_sorted(visited) == [0, 1, 2, 3]
  assert list.count(visited, fn(state) { state == 3 }) == 1
}

pub fn astar_cycle_terminates_test() {
  let cycle = graph([#(0, [1]), #(1, [0])])
  let visited = aoc.astar(0, cycle, [], visit, no_estimate)
  assert list.reverse(visited) == [0, 1]
}

pub fn astar_stop_branch_skips_only_that_subtree_test() {
  let visited =
    aoc.astar(
      0,
      tree_to_depth_two,
      [],
      act_on([1], aoc.StopBranch),
      no_estimate,
    )
  assert distinct_sorted(visited) == [0, 1, 2, 5, 6]
}

pub fn astar_stop_all_ends_the_search_test() {
  let visited =
    aoc.astar(0, tree_to_depth_two, [], act_on([1], aoc.StopAll), no_estimate)
  assert list.first(visited) == Ok(1)
}
