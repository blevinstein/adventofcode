import aoc
import gleam/bool
import gleam/dict.{type Dict}
import gleam/int
import gleam/io
import gleam/list
import gleam/option.{type Option, None, Some}
import gleam/result
import gleam/set.{type Set}
import gleam/string

type Barcode =
  List(Option(String))

fn barcode_to_string(barcode: Barcode) -> String {
  barcode
  |> list.map(fn(it) {
    case it {
      Some(s) -> s
      None -> "?"
    }
  })
  |> string.join("")
}

fn take_every(array: List(a), nth: Int) -> List(a) {
  array
  |> list.index_map(fn(item, idx) { #(item, idx) })
  |> list.filter(fn(kv) {
    let #(_, idx) = kv
    int.remainder(idx, nth) == Ok(0)
  })
  |> list.map(fn(kv) { kv.0 })
}

fn range(from: Int, to: Int) -> List(Int) {
  int.range(from, to, list.new(), fn(acc, i) { list.append(acc, [i]) })
}

fn try_code_length(
  barcode: Barcode,
  code_length: Int,
) -> Result(Dict(Int, String), Nil) {
  barcode
  |> list.index_map(fn(it, idx) { #(it, idx) })
  |> list.try_fold(dict.new(), fn(code_map: Dict(Int, String), kv) {
    let #(code, idx) = kv
    use map_idx <- result.try(int.remainder(idx, code_length))
    case dict.get(code_map, map_idx) {
      Ok(existing) if Some(existing) == code || code == None -> Ok(code_map)
      Ok(_) -> Error(Nil)
      Error(_) ->
        case code {
          Some(new_code) -> Ok(dict.insert(code_map, map_idx, new_code))
          None -> Ok(code_map)
        }
    }
  })
}

fn shortest_code(barcode: Barcode) -> Int {
  range(1, list.length(barcode) + 1)
  |> list.find_map(fn(code_length) {
    case try_code_length(barcode, code_length) {
      Ok(_) -> Ok(code_length)
      Error(e) -> Error(e)
    }
  })
  |> result.lazy_unwrap(fn() { panic as "No shortest code found" })
}

pub fn main() -> Nil {
  let barcodes: List(Barcode) =
    aoc.read_input()
    |> string.trim
    |> string.split("\n")
    |> list.map(fn(line) {
      line
      |> string.to_graphemes
      |> list.map(fn(s) {
        case s {
          s if s == "?" -> None
          s -> Some(s)
        }
      })
    })

  // part 1

  //io.println(string.inspect(barcodes
  //  |> list.map(shortest_code)))
  io.println(string.inspect(
    barcodes
    |> list.map(shortest_code)
    |> list.fold(0, fn(a, b) { a + b }),
  ))

  // part 2

  let full_barcode = list.flatten(barcodes)
  // full_barcode is 20k long, too slow for naive checking?
  io.println(string.inspect(shortest_code(full_barcode)))

  Nil
}
