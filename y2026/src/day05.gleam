import aoc
import gleam/int
import gleam/io
import gleam/list
import gleam/result
import gleam/set.{type Set}
import gleam/string

type Button {
  Append(digit: Int)
  Multiply(num: Int)
  Divide(num: Int)
  Transform(from: Int, to: Int)
  Octal
  Backspace
}

fn parse_button(s: String) -> Button {
  let inner =
    s
    |> string.drop_start(1)
    |> string.drop_end(1)
  case inner {
    "*" <> num_str -> {
      let assert Ok(num) = int.parse(num_str)
      Multiply(num)
    }
    "/" <> num_str -> {
      let assert Ok(num) = int.parse(num_str)
      Divide(num)
    }
    "oct" -> Octal
    "bksp" -> Backspace
    rest -> {
      case string.split(rest, "->") {
        [from_str, to_str] -> {
          let assert Ok(from) = int.parse(from_str)
          let assert Ok(to) = int.parse(to_str)
          Transform(from, to)
        }
        [num_str] -> {
          let assert Ok(num) = int.parse(num_str)
          Append(num)
        }
        _ -> panic as { "Unrecognized button: " <> rest }
      }
    }
  }
}

fn apply_button(register: Int, button: Button) -> Int {
  case button {
    Append(d) -> register * 10 + d
    Multiply(d) -> register * d
    Divide(d) -> register / d
    Octal ->
      register
      |> int.to_base8
      |> int.parse
      |> result.lazy_unwrap(fn() { panic as "octal parse failed" })
    Backspace ->
      register
      |> int.to_string
      |> string.drop_end(1)
      |> int.parse
      |> result.unwrap(0)
    Transform(from, to) ->
      register
      |> int.to_string
      |> string.replace(int.to_string(from), int.to_string(to))
      |> int.parse
      |> result.lazy_unwrap(fn() { panic as "transform failed" })
  }
}

pub fn main() -> Nil {
  let buttons =
    aoc.read_input()
    |> string.trim
    |> string.split(" ")
    |> list.map(parse_button)

  io.println(string.inspect(buttons))

  // part 1

  let reachable: Set(Int) =
    aoc.dfs(
      0,
      fn(s) { list.map(buttons, fn(b) { apply_button(s, b) }) },
      set.new(),
      fn(acc, state, path) {
        let acc = set.insert(acc, state)
        case list.length(path) {
          3 -> #(acc, aoc.StopBranch)
          _ -> #(acc, aoc.Continue)
        }
      },
      True,
    )
  //io.println(string.inspect(set.to_list(reachable)))
  io.println(
    reachable
    |> set.to_list
    |> int.sum
    |> int.to_string,
  )

  // part 2

  let reachable_unlimited: Set(Int) =
    aoc.dfs(
      0,
      fn(s) { list.map(buttons, fn(b) { apply_button(s, b) }) },
      set.new(),
      fn(acc, state, _path) {
        case state < 10_000 {
          True -> {
            //echo "size=" <> int.to_string(set.size(acc))
            #(set.insert(acc, state), aoc.Continue)
          }
          False -> {
            #(acc, aoc.StopBranch)
          }
        }
      },
      False,
    )
  //io.println(string.inspect(set.to_list(reachable)))
  io.println(
    reachable_unlimited
    |> set.to_list
    |> int.sum
    |> int.to_string,
  )

  Nil
}
