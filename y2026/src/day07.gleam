import aoc
import gleam/bool
import gleam/dict.{type Dict}
import gleam/int
import gleam/list.{Continue, Stop}
import gleam/set
import gleam/string
import point.{type Point, Point}

type Instruction {
  At(Point)
  Between(String, String)
  Offset(String, Point)
}

type Equation {
  // 0 == p + sum(dict[s] * i)
  Equation(Point, Dict(String, Int))
}

fn range(from: Int, to: Int) -> List(Int) {
  int.range(from, to, list.new(), fn(acc, i) { list.append(acc, [i]) })
}

fn parse_instruction(raw_instruction: String) -> Instruction {
  case raw_instruction {
    "at " <> p_str -> {
      let assert Ok(p) = point.parse(p_str)
      At(p)
    }
    "between " <> ps -> {
      let assert Ok(#(p1, p2)) = string.split_once(ps, " and ")
      Between(p1, p2)
    }
    _ -> {
      let assert Ok(#(offset_str, offset_id)) =
        string.split_once(raw_instruction, " from ")
      let assert Ok(offset) = point.parse(offset_str)
      Offset(offset_id, offset)
    }
  }
}

pub fn main() -> Nil {
  let input: List(#(String, Instruction)) =
    aoc.read_input()
    |> string.trim
    |> string.split("\n")
    |> list.map(fn(line) {
      let assert Ok(#(id, raw_instruction)) = string.split_once(line, " is ")
      #(id, parse_instruction(raw_instruction))
    })

  let input_size =
    set.size(
      input
      |> list.map(fn(entry) {
        let #(id, _) = entry
        entry
      })
      |> set.from_list,
    )

  // part 1
  // topo sort!
  let values =
    range(0, input_size)
    |> list.fold_until(dict.new(), fn(value_map, _) {
      use <- bool.guard(
        input
          |> list.all(fn(entry) {
            let #(id, _) = entry
            dict.has_key(value_map, id)
          }),
        Stop(value_map),
      )
      Continue(
        input
        |> list.fold(value_map, fn(value_map, entry) {
          let #(id, instruction) = entry
          use <- bool.guard(dict.has_key(value_map, id), value_map)
          case instruction {
            At(p) -> dict.insert(value_map, id, p)
            Between(a, b) ->
              case dict.get(value_map, a), dict.get(value_map, b) {
                Ok(point_a), Ok(point_b) ->
                  dict.insert(
                    value_map,
                    id,
                    point.div(point.add(point_a, point_b), 2),
                  )
                _, _ -> value_map
              }
            Offset(a, offset) ->
              case dict.get(value_map, a) {
                Ok(point_a) ->
                  dict.insert(value_map, id, point.add(point_a, offset))
                _ -> value_map
              }
          }
        }),
      )
    })
  echo dict.get(values, "SHOVEL")

  // part 2
  // convert remaining input terms to equations
  // identify the unknowns (which ids have no instruction)
  // find the equation that defines X
  // try to find other equations to cancel out the unknowns

  Nil
}
