import argv
import simplifile

/// Reads the file named by the first command-line argument.
pub fn read_input() -> String {
  case argv.load().arguments {
    [path, ..] ->
      case simplifile.read(path) {
        Ok(contents) -> contents
        Error(error) ->
          panic as {
            "Could not read "
            <> path
            <> ": "
            <> simplifile.describe_error(error)
          }
      }
    [] -> panic as "Usage: gleam run -m dayNN -- <input file>"
  }
}
