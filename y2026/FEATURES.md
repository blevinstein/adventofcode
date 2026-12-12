# Gleam feature log

## Day 1

- Command-line arguments with `argv.load().arguments` and list pattern matching
- File reading with `simplifile.read` and explicit `Result` handling using `case`
- Immutable local bindings and rebinding by shadowing with `let`
- Pipelines with `|>`, including the need to group piped expressions with `{ ... }`
- Anonymous functions with `fn(x) { ... }`
- Tuples and positional tuple access with `.0` and `.1`
- `gleam/string`: `trim`, `split`, `join`, `inspect`
- `gleam/int`: `parse`, `compare`, `to_string`
- `gleam/list`: `try_map`, `fold`, `sort`, `take`, `map`
- `gleam/dict`: `Dict`, `new`, `upsert`, `to_list`
- `gleam/option`: `Option` and `unwrap`
- `gleam/result`: `lazy_unwrap`
- Printing with `gleam/io.println`; Erlang runtime reflection can display lists of printable integers as charlists

## Day 2

- Module constants with `const`
- Case guards (`n if n > pos ->`)
- `let assert Ok(...)` for irrefutable-in-practice `Result` extraction
- `gleam/string`: `to_graphemes`
- `gleam/dict`: `from_list`, `get`
- `gleam/list`: `index_map`

## Day 3

- `use` expressions (callback sugar) to flatten nested loops, with a user-defined `sum_over` helper that takes its callback last
- `gleam/bool`: `guard` for early returns inside `use` blocks
- `gleam/int`: `range` (an exclusive-end fold)
- Boolean operators `&&`, `||`, `!` with short-circuiting
- Typed function parameters and return types, including a generic `grid_at` over `t`
- `glearray`: `from_list`, `get`, `length`
- Block expressions (`let x = { ... }`) to scope a `use` chain

## Day 4

- Type aliases (`type Barcode = List(Option(String))`)
- `gleam/option`: `Some` and `None` as constructor patterns
- `case` with multiple subjects (`case a, b { Ok(_), None -> ... }`) and a guard on one branch
- Matching string literals directly in `case` patterns
- `panic as "message"`
- `gleam/list`: `try_fold` (early exit on `Error`), `find_map` (first `Ok`), `flatten`, `append`, `new`, `length`
- `gleam/dict`: `insert`
- `gleam/int`: `remainder`
- Unqualified imports of types and constructors (`import gleam/dict.{type Dict}`, `import gleam/option.{None, Some}`)

## Day 5

- Custom types with several variants and labelled fields (`type Button { Append(digit: Int) ... Octal ... }`), including variants with no fields, and a `pub type` enum (`SearchAction`)
- String prefix patterns (`"*" <> num_str ->`) in `case`
- Exact-length list patterns on a `string.split` result (`[from_str, to_str]`, `[num_str]`)
- Writing a generic higher-order function in the shared `aoc` module: type variables (`s`, `a`) and function-typed parameters (`neighbors: fn(s) -> List(s)`)
- Tail-recursive loop with an explicit stack and accumulator parameters, popping with a nested pattern (`let assert [[current_state, ..path], ..stack] = stack`)
- Case guard using negation and `||` (`Ok(d) if !depth_aware || d <= current_depth`)
- Integer division with `/`, and digit separators in numeric literals (`10_000`)
- `gleam/string`: `drop_start`, `drop_end`, `replace`
- `gleam/int`: `to_base8`, `sum`
- `gleam/result`: `unwrap`
- `gleam/set`: `Set`, `new`, `insert`, `to_list`
- `gleam/list`: `contains`

## Day 6

- Multiple modules: a `point.gleam` record type whose type and constructor share a name (`type Point { Point(x: Int, y: Int) }`), imported with `import point.{type Point, Point}`
- Record field access with `.x` and `.y`, and constructing records positionally
- Function captures with `_` (`grid_position(graph, _, first_corner, ...)`)
- Passing functions as arguments (`predicate: fn(Int) -> Bool`) and returning an `Option` accumulator
- Option pattern with a guard inside a multi-subject `case` (`Some(best), _ if path_len >= best ->`)
- Tuples used as a small matrix, destructured with `let #(dxx, dxy, dyx, dyy) = m`
- `let assert Some(...)` in addition to `let assert Ok(...)`
- Unary negation (`-x`)
- `echo` for debug printing
- `gleam/string`: `split_once`
- `gleam/list`: `flat_map`, `filter_map`, `max`, `first`
- `gleam/dict`: `map_values`
- `gleam/int`: `absolute_value`, `min`, `max`

## Day 7

- `assert` expressions for invariants (`assert scalar != 0`, `assert dict.size(terms) == 1`), alongside `let assert`
- `use` with `result.try` to chain fallible steps, destructuring a tuple pattern in the `use` binding (`use #(x_str, y_str) <- result.try(...)`)
- `pub const` holding a record (`pub const zero = Point(0, 0)`)
- Structural `==` on records (`k == point.zero`)
- Unqualified imports of constructors from another module (`import gleam/list.{Continue, Stop}`)
- `gleam/list`: `fold_until` with `ContinueOrStop` (`Continue`/`Stop`), `all`
- Writing a reusable looping helper (`aoc.loop`) whose step function returns `ContinueOrStop`, replacing a bounded `range` loop
- Modeling a linear system as data: a custom type holding a `Dict` of coefficients, with `mul`/`add`/`div`/`simplify` operations and pivot-based elimination
- Third-party package from the wider ecosystem: `gleam_community/maths` (`maths.gcd`)
- `gleam/dict`: `size`, `keys`, `values`, `has_key`
- `gleam/set`: `fold`, `size`

## Day 9

- Extracting shared code into small modules with their own types and public constants: `direction.gleam` (an enum type, `pub const all`, and `case`-based `unit`/`reverse`) and `grid.gleam`
- Parameterised type alias (`pub type Grid(t) = Dict(Point, t)`), used as `Grid(String)`
- Generic custom type with a payload on every variant (`SearchAction(a)`: `Continue(a)`, `StopBranch(a)`, `StopAll(a)`), so a search reducer returns the accumulator and the control action together
- Alternative patterns in `case` (`Error(_) | Ok("#") -> ...`), with literal strings nested inside constructor patterns
- Multi-subject `case` over `Option` values and function results (`Some(True), False -> ...`)
- `let assert [a, b] = ...` and `let assert [x, ..rest] = ...` for list shapes that must hold; a missed case surfaced as a `let assert` failure on `[]`, which was the debugging signal
- `use <- bool.guard(cond, early_value)` where the early value is itself a `case` expression returning a `Result`
- Chaining fallible steps inside `filter_map` with `use x <- result.try(...)`
- Function return type `Result(List(...), Nil)` for "no useful error, just fail" (pruning a search branch)
- Tuples as DFS state and accumulator (`#(grid, segments, unknowns)`, `#(end_points, visited)`); threading an accumulator through a nested `aoc.dfs` call inside `dict.fold`
- `gleam/order`: `break_tie` for multi-key sorting, `reverse` for a descending comparator
- `gleam/list`: `partition`, `any`, `filter`, plus `sort` with a custom comparator
- `gleam/dict`: `fold`
- `gleam/set`: `contains`
- Debugging a long-running search: `echo` of intermediate state and `gleam run -m <module> -- <file>` on small inputs

## Day 10

- Modelling grid cells as an enum (`type Square { Path Crystal Robot Shelter }`), with `parse_square` and `square_to_string` converting at the boundary, so the rest of the code matches exhaustively on variants instead of strings
- Alternative patterns over bare variants (`Shelter | Path | Robot -> Ok(new_position)`)
- Using a default when a lookup fails (`dict.get(g, p) |> result.unwrap(Crystal)`) so that off-grid squares behave as walls
- Splitting input into sections with `string.split("\n\n")` and parsing each into a `#(Grid(Square), List(Point))` tuple
- Writing generic search helpers in `aoc` that share the `SearchAction(a)` reducer interface: `bfs`, and `astar` with a `score: fn(s) -> Int` heuristic argument
- Using a heuristic as a first-class function that closes over per-region data (`destinations`)
- Third-party packages: `gleam_deque` for the BFS queue (`from_list`, `pop_front`, `push_back`, `is_empty`) and `gleamy_structures` for the A* priority queue (`new`/`from_list` with a comparator, `push`, `pop`, `is_empty`), added with `gleam add`
- Module aliasing with `import gleamy/priority_queue.{type Queue} as pq`
- Passing `int.compare` results through a custom comparator for a min-heap
- A* bookkeeping with a `Dict(state, depth)` (the "re-expand if reached shallower" rule from DFS) checked at pop time instead of a push-time visited set
- `gleam/list`: `map2`, `max`, `each`
- `gleam/dict`: `filter`
- `gleam/int`: `product`
- `gleam/option`: `lazy_unwrap`
- Debugging performance by measuring the search: comparing nodes expanded under different heuristics, and testing `bool.guard` evaluation order (its first branch is evaluated eagerly)

## Day 11

- Record update syntax (`Range(..range, from: Some(v))`, `Assignment(..assignment, condition: None)`)
- Reading a field shared by every variant of a custom type (`cond.value` on `Lt(_) | Gt(_)`)
- `case` on four subjects at once, with literal integer patterns (`1`, `-1`), constructor patterns, and a guard per arm
- `gleam/option`: `map`, `values`
- `gleam/list`: `index_fold`, `reverse`, `drop`, `flat_map` for one-to-many steps
- `gleam/set`: `Set`, `from_list`, `to_list`, `size`
- `gleam/order`: matching on `order.Lt`, `order.Eq`, `order.Gt` from a user-supplied comparator
- A generic binary search over `glearray.Array(a)` taking a `compare: fn(a, a) -> Order` argument
- Progress output on stderr (`io.print_error`) with `\r` and an erase-line escape, moved into `aoc` as shared helpers
- Algorithm: piecewise-affine ranges forward, point preimages backward, and a meet-in-the-middle count using sorted points and ranks

## Day 12

- Type annotation on a `let` binding for a nested generic type (`let mundane_graphs: Dict(String, Dict(Point, Dict(Point, Int))) = ...`)
- Using `int.range` as a fold over levels, with a `Dict` as the accumulator that each iteration replaces (`int.range(0, 9, mundane_graphs, fn(prev_graphs, iteration) { ... })`)
- Integer powers via `int.power` and `float.round`, with `result.map(float.round)` to convert the `Result(Float, Nil)`
- Modulo with `%` (`point.mod`) alongside `/` for splitting a coordinate into block index and local offset
- `string.slice` to take a one-character id from a prefix-pattern match
- Discarding part of a destructured tuple with a named underscore (`let #(_p, costs) = entry`)
- Weighted shortest paths: `aoc.djikstra`, built on `aoc.loop` and the priority queue, using lazy deletion (push duplicate entries with cumulative cost, skip a popped node already in the distance dict) because the queue has no decrease-key
- `gleam/set` as a membership index (`set.contains` for stitching and edge filters) replacing `list.contains`
- Algorithm: hierarchical "portal" summaries. Each room type at each level is reduced to door-to-door costs (`Dict(Point, Dict(Point, Int))`), prunes dead-end doors, and the next level is built by translating child coordinates, stitching adjacent doors at cost 1, and running Dijkstra from each outer door
- Debugging: validated the hierarchical answer against a brute-force Dijkstra over the expanded cells on a smaller depth (matched at 125x125), then found the remaining mismatch was an off-by-one in the number of expansions
