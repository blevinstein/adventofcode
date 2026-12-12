import argv
import gleam/bool
import gleam/deque.{type Deque}
import gleam/dict.{type Dict}
import gleam/int
import gleam/io
import gleam/list.{type ContinueOrStop}
import gleam/option.{None, Some}
import gleam/set.{type Set}
import gleamy/priority_queue.{type Queue} as pq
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

pub fn bfs(
  initial_state: s,
  neighbors: fn(s) -> List(s),
  initial_acc: a,
  visit: fn(a, s, List(s)) -> SearchAction(a),
) -> a {
  bfs_internal(
    neighbors,
    initial_acc,
    visit,
    set.from_list([initial_state]),
    deque.from_list([[initial_state]]),
  )
}

fn bfs_internal(
  neighbors: fn(s) -> List(s),
  acc: a,
  visit: fn(a, s, List(s)) -> SearchAction(a),
  visited: Set(s),
  queue: Deque(List(s)),
) -> a {
  use <- bool.guard(deque.is_empty(queue), acc)
  let assert Ok(#([current_state, ..path], queue)) = deque.pop_front(queue)

  let outcome = visit(acc, current_state, path)
  case outcome {
    Continue(acc) -> {
      let current_neighbors = neighbors(current_state)
      let neighbor_paths =
        list.filter_map(current_neighbors, fn(new_state) {
          case set.contains(visited, new_state) {
            True -> Error(Nil)
            False -> Ok([new_state, current_state, ..path])
          }
        })
      let visited =
        list.fold(neighbor_paths, visited, fn(visited, path) {
          let assert [new_state, ..] = path
          set.insert(visited, new_state)
        })
      let queue =
        neighbor_paths
        |> list.fold(queue, fn(queue, neighbor_path) {
          deque.push_back(queue, neighbor_path)
        })
      bfs_internal(neighbors, acc, visit, visited, queue)
    }
    StopBranch(acc) -> {
      bfs_internal(neighbors, acc, visit, visited, queue)
    }
    StopAll(acc) -> acc
  }
}

pub fn astar(
  initial_state initial_state: s,
  neighbors neighbors: fn(s) -> List(s),
  initial_acc initial_acc: a,
  visit visit: fn(a, s, List(s)) -> SearchAction(a),
  score score: fn(s) -> Int,
) -> a {
  astar_internal(
    neighbors,
    initial_acc,
    visit,
    dict.new(),
    pq.from_list([[initial_state]], fn(a, b) {
      let estimate = fn(path) {
        let assert [curr_state, ..] = path
        score(curr_state) + list.length(path)
      }
      int.compare(estimate(a), estimate(b))
    }),
  )
}

fn astar_internal(
  neighbors: fn(s) -> List(s),
  acc: a,
  visit: fn(a, s, List(s)) -> SearchAction(a),
  depth_seen: Dict(s, Int),
  queue: Queue(List(s)),
) -> a {
  use <- bool.guard(pq.is_empty(queue), acc)
  let assert Ok(#([current_state, ..path], queue)) = pq.pop(queue)
  let current_depth = list.length(path)
  case dict.get(depth_seen, current_state) {
    Ok(d) if d <= current_depth -> {
      astar_internal(neighbors, acc, visit, depth_seen, queue)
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
          let queue =
            neighbor_paths
            |> list.fold(queue, fn(queue, neighbor_path) {
              pq.push(queue, neighbor_path)
            })
          astar_internal(neighbors, acc, visit, depth_seen, queue)
        }
        StopBranch(acc) -> {
          astar_internal(neighbors, acc, visit, depth_seen, queue)
        }
        StopAll(acc) -> acc
      }
    }
  }
}

pub fn djikstra(
  initial_state: s,
  neighbors: fn(s) -> List(#(s, Int)),
) -> Dict(s, Int) {
  let #(result, _) =
    loop(
      #(
        dict.new(),
        pq.from_list([#(initial_state, 0)], fn(a, b) { int.compare(a.1, b.1) }),
      ),
      fn(state, _) {
        let #(dist, queue) = state
        use <- bool.guard(pq.is_empty(queue), list.Stop(state))
        let assert Ok(#(#(node, cost), queue)) = pq.pop(queue)
        use <- bool.guard(
          dict.has_key(dist, node),
          list.Continue(#(dist, queue)),
        )
        list.Continue(#(
          dict.insert(dist, node, cost),
          neighbors(node)
            |> list.fold(queue, fn(queue, entry) {
              let #(neighbor, neighbor_cost) = entry
              pq.push(queue, #(neighbor, cost + neighbor_cost))
            }),
        ))
      },
    )
  result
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

const clear_line = "\r\u{001b}[2K"

pub fn progress(message: String) -> Nil {
  io.print_error(clear_line <> message)
}

pub fn progress_every(index: Int, every: Int, message: fn() -> String) -> Nil {
  case index % every == 0 {
    True -> progress(message())
    False -> Nil
  }
}

pub fn progress_done() -> Nil {
  io.println_error("")
}
