import argv
import gleam/bool
import gleam/dict.{type Dict}
import gleam/list.{type ContinueOrStop}
import gleam/option.{None, Some}
import simplifile

/// Reads the file named by the first command-line argument.
pub fn read_input() -> String {
  case argv.load().arguments {
    [path, ..] ->
      case simplifile.read(path) {
        Ok(contents) -> contents
        Error(error) ->
          panic as {
            "Could not read "
            <> path
            <> ": "
            <> simplifile.describe_error(error)
          }
      }
    [] -> panic as "Usage: gleam run -m dayNN -- <input file>"
  }
}

pub fn check_flag(flag) -> Bool {
  list.contains(argv.load().arguments, flag)
}

pub type SearchAction(a) {
  Continue(a)
  StopBranch(a)
  StopAll(a)
}

// tail recursive DFS implementation
pub fn dfs(
  initial_state: s,
  neighbors: fn(s) -> List(s),
  initial_acc: a,
  visit: fn(a, s, List(s)) -> SearchAction(a),
  depth_aware: Bool,
) -> a {
  dfs_internal(
    neighbors,
    initial_acc,
    visit,
    dict.new(),
    [[initial_state]],
    depth_aware,
  )
}

fn dfs_internal(
  neighbors: fn(s) -> List(s),
  acc: a,
  visit: fn(a, s, List(s)) -> SearchAction(a),
  depth_seen: Dict(s, Int),
  stack: List(List(s)),
  depth_aware: Bool,
) -> a {
  use <- bool.guard(list.is_empty(stack), acc)
  let assert [[current_state, ..path], ..stack] = stack
  let current_depth = list.length(path)
  case dict.get(depth_seen, current_state) {
    Ok(d) if !depth_aware || d <= current_depth -> {
      dfs_internal(neighbors, acc, visit, depth_seen, stack, depth_aware)
    }
    _ -> {
      let depth_seen = dict.insert(depth_seen, current_state, current_depth)
      let outcome = visit(acc, current_state, path)
      case outcome {
        Continue(acc) -> {
          let current_neighbors = neighbors(current_state)
          let neighbor_paths =
            list.map(current_neighbors, fn(new_state) {
              [new_state, current_state, ..path]
            })
          let stack = list.append(neighbor_paths, stack)
          dfs_internal(neighbors, acc, visit, depth_seen, stack, depth_aware)
        }
        StopBranch(acc) -> {
          dfs_internal(neighbors, acc, visit, depth_seen, stack, depth_aware)
        }
        StopAll(acc) -> acc
      }
    }
  }
}

pub fn loop(acc: a, step: fn(a, Int) -> ContinueOrStop(a)) {
  loop_internal(acc, step, 0)
}

fn loop_internal(acc: a, step: fn(a, Int) -> ContinueOrStop(a), step_num: Int) {
  case step(acc, step_num) {
    list.Continue(v) -> loop_internal(v, step, step_num + 1)
    list.Stop(v) -> v
  }
}

pub fn multimap_from_list(entries: List(#(k, v))) -> Dict(k, List(v)) {
  entries
  |> list.fold(dict.new(), fn(acc, entry) {
    let #(k, v) = entry
    dict.upsert(acc, k, fn(old_v) {
      case old_v {
        Some(vs) -> [v, ..vs]
        None -> [v]
      }
    })
  })
}

pub fn or_die(r: Result(a, e)) -> a {
  case r {
    Ok(result) -> result
    Error(_) -> panic
  }
}
