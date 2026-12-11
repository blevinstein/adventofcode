import aoc
import gleam/bool
import gleam/int
import gleam/list
import gleam/option.{type Option, None, Some}
import gleam/order.{type Order}
import gleam/set.{type Set}
import gleam/string
import glearray.{type Array}

type Condition {
  Lt(value: Int)
  Gt(value: Int)
}

type Operand {
  Register
  Value(value: Int)
}

type Operator {
  Plus
  Minus
}

type Assignment {
  Assignment(
    a: Operand,
    b: Operand,
    operator: Operator,
    condition: Option(Condition),
  )
}

fn parse_assignment(s: String) -> Assignment {
  let parts = s |> string.split(" ")
  case parts {
    ["acc", "=", a_part, operator, b_part] ->
      Assignment(
        parse_operand(a_part),
        parse_operand(b_part),
        parse_operator(operator),
        None,
      )
    ["acc", "=", a_part, operator, b_part, "if", "acc", "<", compare_part] ->
      Assignment(
        parse_operand(a_part),
        parse_operand(b_part),
        parse_operator(operator),
        Some(Lt(int.parse(compare_part) |> aoc.or_die)),
      )
    ["acc", "=", a_part, operator, b_part, "if", "acc", ">", compare_part] ->
      Assignment(
        parse_operand(a_part),
        parse_operand(b_part),
        parse_operator(operator),
        Some(Gt(int.parse(compare_part) |> aoc.or_die)),
      )
    _ -> panic
  }
}

fn parse_operand(s: String) -> Operand {
  case s {
    "acc" -> Register
    _ -> int.parse(s) |> aoc.or_die |> Value
  }
}

fn parse_operator(s: String) -> Operator {
  case s {
    "+" -> Plus
    "-" -> Minus
    _ -> panic
  }
}

fn eval_condition(condition: Condition, input: Int) -> Bool {
  case condition {
    Lt(v) -> input < v
    Gt(v) -> input > v
  }
}

fn eval_operator(operator: Operator) -> fn(Int, Int) -> Int {
  case operator {
    Plus -> fn(a, b) { a + b }
    Minus -> fn(a, b) { a - b }
  }
}

fn run_assignments(assignments: List(Assignment), input: Int) -> Int {
  assignments
  |> list.fold(input, fn(acc, assignment) {
    let eval_operand = fn(operand) {
      case operand {
        Register -> acc
        Value(v) -> v
      }
    }
    case assignment {
      Assignment(a, b, operator, Some(cond)) -> {
        case eval_condition(cond, acc) {
          True -> eval_operator(operator)(eval_operand(a), eval_operand(b))
          False -> acc
        }
      }
      Assignment(a, b, operator, None) -> {
        eval_operator(operator)(eval_operand(a), eval_operand(b))
      }
    }
  })
}

type Range {
  Range(from: Option(Int), to: Option(Int), slope: Int, c: Int)
}

fn transform_range(range: Range, assignment: Assignment) -> List(Range) {
  case assignment {
    // evaluation conditions and recurse
    Assignment(_, _, _, Some(cond)) -> {
      // find limiting value v in input
      // v = slope * x + c
      // x = (v - c) / slope
      let input_v = { cond.value - range.c } / range.slope

      case range.from, range.to, range.slope, cond {
        // whole range is affected
        _, Some(t), 1, Lt(_) if t < input_v ->
          transform_range(range, Assignment(..assignment, condition: None))
        Some(t), _, -1, Lt(_) if t > input_v ->
          transform_range(range, Assignment(..assignment, condition: None))
        Some(t), _, 1, Gt(_) if t > input_v ->
          transform_range(range, Assignment(..assignment, condition: None))
        _, Some(t), -1, Gt(_) if t < input_v ->
          transform_range(range, Assignment(..assignment, condition: None))
        // unaffected
        Some(t), _, 1, Lt(_) if t >= input_v -> [range]
        _, Some(t), -1, Lt(_) if t <= input_v -> [range]
        _, Some(t), 1, Gt(_) if t <= input_v -> [range]
        Some(t), _, -1, Gt(_) if t >= input_v -> [range]
        // partial range is affected
        _, _, 1, Lt(_) | _, _, -1, Gt(_) -> [
          Range(..range, from: Some(input_v)),
          ..transform_range(
            Range(..range, to: Some(input_v - 1)),
            Assignment(..assignment, condition: None),
          )
        ]
        _, _, -1, Lt(_) | _, _, 1, Gt(_) -> [
          Range(..range, to: Some(input_v)),
          ..transform_range(
            Range(..range, from: Some(input_v + 1)),
            Assignment(..assignment, condition: None),
          )
        ]
        _, _, _, _ -> panic
      }
    }
    // addition or subtraction that adds a constant
    Assignment(Register, Value(v), Plus, None)
    | Assignment(Value(v), Register, Plus, None) -> [
      Range(..range, c: range.c + v),
    ]
    Assignment(Register, Value(v), Minus, None) -> [
      Range(..range, c: range.c - v),
    ]
    // subtraction that inverts the slope
    Assignment(Value(v), Register, Minus, None) -> [
      Range(..range, c: v - range.c, slope: -range.slope),
    ]
    _ -> panic
  }
}

fn transform(
  ranges: List(Range),
  assignments: List(Assignment),
) -> List(Range) {
  aoc.progress(
    "transform: "
    <> int.to_string(list.length(assignments))
    <> " steps left, "
    <> int.to_string(list.length(ranges))
    <> " ranges",
  )
  case assignments {
    [] -> ranges
    [assignment, ..rest_assignments] ->
      list.flat_map(ranges, transform_range(_, assignment))
      |> transform(rest_assignments)
  }
}

fn reverse_transform_value(result: Int, assignment: Assignment) -> List(Int) {
  case assignment {
    // apply a condition
    Assignment(_, _, _, Some(cond)) -> {
      let assert [reversed] =
        reverse_transform_value(
          result,
          Assignment(..assignment, condition: None),
        )
      option.values([
        case eval_condition(cond, reversed) {
          True -> Some(reversed)
          False -> None
        },
        case eval_condition(cond, result) {
          False -> Some(result)
          True -> None
        },
      ])
    }
    // addition or subtraction that adds a constant
    Assignment(Register, Value(v), Plus, None)
    | Assignment(Value(v), Register, Plus, None) -> [result - v]
    Assignment(Register, Value(v), Minus, None) -> [result + v]
    // subtraction that inverts the slope
    Assignment(Value(v), Register, Minus, None) -> [v - result]
    _ -> panic
  }
}

fn reverse_transform(
  values: Set(Int),
  assignments: List(Assignment),
) -> Set(Int) {
  aoc.progress(
    "reverse: "
    <> int.to_string(list.length(assignments))
    <> " steps left, "
    <> int.to_string(set.size(values))
    <> " values",
  )
  case assignments {
    [] -> values
    [assignment, ..rest_assignments] ->
      values
      |> set.to_list
      |> list.flat_map(reverse_transform_value(_, assignment))
      |> set.from_list
      |> reverse_transform(rest_assignments)
  }
}

fn range_apply(range: Range) -> Range {
  case range.slope < 0 {
    True ->
      Range(
        range.to |> option.map(fn(v) { v * range.slope + range.c }),
        range.from |> option.map(fn(v) { v * range.slope + range.c }),
        1,
        0,
      )
    False ->
      Range(
        range.from |> option.map(fn(v) { v * range.slope + range.c }),
        range.to |> option.map(fn(v) { v * range.slope + range.c }),
        1,
        0,
      )
  }
}

// find the index of the smallest value in `array` greater than or equal to `a`
fn binary_search(
  array: Array(a),
  compare: fn(a, a) -> Order,
  target: a,
) -> Int {
  let #(_, result) =
    aoc.loop(#(0, glearray.length(array)), fn(window, _) {
      let #(bottom, top) = window
      use <- bool.guard(top == bottom, list.Stop(window))
      let mid = { bottom + top } / 2
      case compare(glearray.get(array, mid) |> aoc.or_die, target) {
        order.Lt -> list.Continue(#(mid + 1, top))
        order.Eq -> list.Stop(#(mid, mid))
        order.Gt -> list.Continue(#(bottom, mid))
      }
    })
  result
}

pub fn main() -> Nil {
  let assignments =
    aoc.read_input()
    |> string.trim
    |> string.split("\n")
    |> list.map(fn(line) { parse_assignment(line) })

  // part 1
  echo run_assignments(assignments, 2026)

  // part 2
  let half_assignments = list.length(assignments) / 2
  let #(first_half_assignments, second_half_assignments) =
    assignments |> list.split(half_assignments)
  let ranges = transform([Range(None, None, 1, 0)], first_half_assignments)
  aoc.progress_done()
  let inputs =
    reverse_transform(
      set.from_list([2026]),
      list.reverse(second_half_assignments),
    )
    |> set.to_list
    |> list.sort(int.compare)
    |> glearray.from_list
  aoc.progress_done()
  let output_ranges = ranges |> list.map(range_apply)
  let total = list.length(output_ranges)
  let result =
    output_ranges
    |> list.index_fold(0, fn(acc, range, index) {
      aoc.progress_every(index, 10_000, fn() {
        "crossing: "
        <> int.to_string(index)
        <> " / "
        <> int.to_string(total)
        <> " ranges, count so far "
        <> int.to_string(acc)
      })
      let start_index =
        range.from
        |> option.map(binary_search(inputs, int.compare, _))
        |> option.unwrap(0)
      let end_index =
        range.to
        |> option.map(fn(v) { binary_search(inputs, int.compare, v + 1) })
        |> option.unwrap(glearray.length(inputs))
      acc + end_index - start_index
    })
  aoc.progress_done()
  echo result

  Nil
}
