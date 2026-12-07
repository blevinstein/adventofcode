# 2026: Gleam

Language: [Gleam](https://gleam.run), targeting Erlang (the default). Installed
via Homebrew (`brew install gleam`, which pulls in Erlang and rebar3).

## Layout

- `src/hello_world.gleam`: hello world entrypoint
- `src/aoc.gleam`: shared helpers (scaffolding), e.g. `read_input()`
- `src/template.gleam`: blank day module that `scripts/new-day.sh` copies
- `src/dayNN.gleam`: one module per day, each with a `pub fn main()`
- `data/NN/`: `test_input.txt` (committed) and `input.txt` (gitignored)
- `scripts/new-day.sh <day>`: creates the day module and data dir; downloads input
  when `AOC_SESSION` is set

## Commands

Run from `y2026/`:

- `gleam run -m <module> -- <args>` runs that module's `pub fn main()`, e.g.
  `gleam run -m hello_world` or `gleam run -m day01 -- data/01/test_input.txt`.
  There is no `src/y2026.gleam`, so a bare `gleam run` fails.
- `gleam test` runs `test/*_test.gleam` with gleeunit
- `gleam format` formats code
- `gleam check` type-checks without building
- `gleam add <package>` adds a dependency

## Dependencies

- `simplifile`: file IO (the stdlib has none)
- `argv`: command-line arguments
- `glearray`: arrays with indexed access
- `gleam_stdlib` is held below 1.3.0 until that release is at least 7 days old.

## Documentation links

- Language tour: https://tour.gleam.run
- Documentation hub: https://gleam.run/documentation/
- Cheatsheets: https://gleam.run/cheatsheets/gleam-for-rust-users/,
  https://gleam.run/cheatsheets/gleam-for-python-users/
- Standard library: https://hexdocs.pm/gleam_stdlib/ (deep-link modules, e.g.
  https://hexdocs.pm/gleam_stdlib/gleam/list.html#fold)
- simplifile: https://hexdocs.pm/simplifile/
- argv: https://hexdocs.pm/argv/
- gleeunit: https://hexdocs.pm/gleeunit/
- Package index: https://packages.gleam.run
- Writing Gleam (project layout, `gleam` CLI): https://gleam.run/writing-gleam/
