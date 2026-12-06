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
