import argv
import gleam/dict
import gleam/int
import gleam/io
import gleam/list
import gleam/option
import gleam/string
import simplifile

pub fn main() -> Nil {
  let input_file = case argv.load().arguments {
    [filename] -> filename
    _ -> panic as "Missing required input argument"
  }
  let raw_input = case simplifile.read(input_file) {
    Ok(contents) -> contents
    Error(error) -> panic as simplifile.describe_error(error)
  }
  let assert Ok(inputs) =
    raw_input
    |> string.trim
    |> string.split(on: "\n")
    |> list.try_map(int.parse)
  let freq_map =
    list.fold(inputs, dict.new(), fn(d, num) {
      dict.upsert(d, num, fn(v) { option.unwrap(v, 0) + 1 })
    })

  // part 1

  let top_freq =
    dict.to_list(freq_map)
    |> list.sort(by: fn(a, b) { int.compare(b.1, a.1) })
    |> list.take(3)
  io.println(
    top_freq
    |> list.map(fn(kv) { int.to_string(kv.0) <> " => " <> int.to_string(kv.1) })
    |> string.join("\n"),
  )
  let part_one =
    top_freq
    |> list.fold(1, fn(acc, kv) { acc * kv.0 })
  io.println(int.to_string(part_one))

  // part 2

  let bottom_freq =
    dict.to_list(freq_map)
    |> list.sort(by: fn(a, b) { int.compare(a.1, b.1) })
    |> list.take(3)
  io.println(
    bottom_freq
    |> list.map(fn(kv) { int.to_string(kv.0) <> " => " <> int.to_string(kv.1) })
    |> string.join("\n"),
  )
  let part_two =
    bottom_freq
    |> list.fold(1, fn(acc, kv) { acc * kv.0 })
  io.println(int.to_string(part_two))
}
