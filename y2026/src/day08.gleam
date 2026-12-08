import aoc
import gleam/bool
import gleam/float
import gleam/int
import gleam/list.{Continue, Stop}
import gleam/string

fn char_at(seed: String, pos: Int) -> String {
  let seed_len = string.length(seed)
  use <- bool.guard(pos < seed_len, string.slice(seed, pos, 1))
  // pos is a 0-based index
  // length at step N = seed_len + N / 2 + N^2 / 2 (step N appends N characters)
  // pos is added by the smallest N with length >= pos + 1, solve for N
  // 0 = N^2 + N + 2 * (seed_len - pos - 1)
  // quadratic, A = 1, B = 1, C = 2 * (seed_len - pos - 1)
  // N = ceil((-1 + sqrt(1 - 8 * (seed_len - pos - 1))) / 2)
  let assert Ok(det_sqrt) =
    float.square_root(1.0 -. 8.0 *. int.to_float(seed_len - pos - 1))
  let step = float.truncate(float.ceiling({ -1.0 +. det_sqrt } /. 2.0))
  let prev_step_len = seed_len + { step - 1 } * step / 2
  let step_index = pos - prev_step_len
  // reverse here: step N appended the reverse of the characters at 0-based
  // indices N - 1 ..= 2N - 2
  // mapped_index = (step - 1) + (step - step_index - 1)
  let mapped_index = 2 * step - step_index - 2
  char_at(seed, mapped_index)
}

pub fn main() -> Nil {
  let assert [seed, start_str, len_str] =
    aoc.read_input()
    |> string.trim
    |> string.split("\n")
    |> list.map(fn(line) {
      let assert Ok(#(_label, str)) = string.split_once(line, ": ")
      str
    })
  let assert Ok(start) = int.parse(start_str)
  let assert Ok(len) = int.parse(len_str)

  // part 1
  let expanded =
    aoc.loop(seed, fn(str, step_num) {
      case string.length(str) >= start + len {
        True -> Stop(str)
        False ->
          Continue(string.append(
            str,
            string.reverse(string.slice(str, step_num, step_num + 1)),
          ))
      }
    })
  echo string.slice(expanded, start - 1, len)

  // part 2
  // instead of creating the whole string, we will just ask for the character at each position, and calculate back to it
  // start is 1-based, char_at takes a 0-based index
  let new_start = start - 1 + 100_000_000_000_000
  let password =
    int.range(0, len, "", fn(acc, i) { acc <> char_at(seed, new_start + i) })
  echo password

  Nil
}
