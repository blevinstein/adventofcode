import argv
import simplifile

pub fn main() -> Nil {
  let input_file = case argv.load().arguments {
    [filename] -> filename
    _ -> panic as "Missing required input argument"
  }
  let _raw_input = case simplifile.read(input_file) {
    Ok(contents) -> contents
    Error(error) -> panic as simplifile.describe_error(error)
  }
  Nil
}
