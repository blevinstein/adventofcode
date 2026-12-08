import aoc
import gleam/bool
import gleam/dict.{type Dict}
import gleam/int
import gleam/io
import gleam/list.{Continue, Stop}
import gleam/result
import gleam/set
import gleam/string
import gleam_community/maths
import point.{type Point}

type Instruction {
  At(Point)
  Between(String, String)
  Offset(String, Point)
}

type Equation {
  // 0 == p + sum(dict[s] * i)
  Equation(Point, Dict(String, Int))
}

fn is_zero(self: Equation) -> Bool {
  let Equation(k, terms) = self
  k == point.zero && dict.size(terms) == 0
}

fn mul(e: Equation, scalar: Int) {
  let Equation(k, terms) = e
  Equation(
    point.mul(k, scalar),
    dict.map_values(terms, fn(_, v) { v * scalar }),
  )
}

fn div(e: Equation, scalar: Int) -> Equation {
  let Equation(k, terms) = e
  assert scalar != 0
  assert list.all(dict.values(terms), fn(c) {
    let assert Ok(rem) = int.remainder(c, scalar)
    rem == 0
  })
  Equation(
    point.div(k, scalar),
    dict.map_values(terms, fn(_, v) { v / scalar }),
  )
}

fn add(a: Equation, b: Equation) {
  let Equation(a_k, a_terms) = a
  let Equation(b_k, b_terms) = b
  let all_keys =
    list.append(dict.keys(a_terms), dict.keys(b_terms))
    |> set.from_list
  Equation(
    point.add(a_k, b_k),
    set.fold(all_keys, dict.new(), fn(acc, id) {
      let result =
        {
          a_terms
          |> dict.get(id)
          |> result.unwrap(0)
        }
        + {
          b_terms
          |> dict.get(id)
          |> result.unwrap(0)
        }
      case result {
        0 -> acc
        _ -> dict.insert(acc, id, result)
      }
    }),
  )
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

fn to_equation(x: String, instruction: Instruction) -> Equation {
  case instruction {
    // x = p  =>> p - x = 0
    At(p) -> Equation(p, dict.from_list([#(x, -1)]))
    // (a + b) / 2 = x =>> a + b - 2 * x = 0
    Between(a, b) ->
      Equation(point.zero, dict.from_list([#(x, -2), #(a, 1), #(b, 1)]))
    // x = a + o =>> a + o - x = 0
    Offset(a, offset) -> Equation(offset, dict.from_list([#(x, -1), #(a, 1)]))
  }
}

fn simplify(self: Equation) -> Equation {
  let Equation(k, terms) = self
  let coefficients = [
    k.x,
    k.y,
    ..{
      terms
      |> dict.to_list
      |> list.map(fn(entry) { entry.1 })
    }
  ]
  let assert Ok(first_coef) = list.first(coefficients)
  let divisor = list.fold(coefficients, first_coef, maths.gcd)
  case divisor {
    0 -> self
    _ -> div(self, divisor)
  }
}

fn solve(equations: List(Equation), label: String) -> Point {
  let final_equations =
    aoc.loop(equations, fn(equations, _) {
      let equation_count = list.length(equations)
      //echo equation_count
      use <- bool.guard(equation_count == 1, Stop(equations))
      let assert [pivot_equation, ..rest] = equations
      let Equation(_k, terms) = pivot_equation
      let assert Ok(#(pivot, pivot_coef)) =
        terms
        |> dict.to_list
        |> list.first

      //echo pivot

      // short-circuit if we picked the label as our pivot
      use <- bool.guard(
        pivot == label,
        Continue(list.append(rest, [pivot_equation])),
      )

      Continue(
        rest
        |> list.filter_map(fn(equation) {
          let Equation(_k, terms) = equation
          case dict.get(terms, pivot) {
            Ok(e_coef) -> {
              let e_scaled = mul(equation, -pivot_coef)
              let pivot_scaled = mul(pivot_equation, e_coef)
              let new_equation = simplify(add(e_scaled, pivot_scaled))
              case is_zero(new_equation) {
                True -> Error(Nil)
                False -> Ok(new_equation)
              }
            }
            Error(_) -> Ok(equation)
          }
        }),
      )
    })
  let assert Ok(final_equation) = list.first(final_equations)
  let Equation(final_k, final_terms) = final_equation
  assert dict.size(final_terms) == 1
  let assert Ok(label_coef) = dict.get(final_terms, label)
  point.div(final_k, -label_coef)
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

  let input_size = list.length(input)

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
  io.println(string.inspect(dict.get(values, "SHOVEL")))

  // part 2
  // convert instructions to equations
  let equations =
    list.map(input, fn(entry) {
      let #(id, inst) = entry
      to_equation(id, inst)
    })
  //echo equations

  echo solve(equations, "X")
  // find the equation that defines X
  // try to find other equations to cancel out the unknowns

  Nil
}
