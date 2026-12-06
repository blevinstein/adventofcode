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
