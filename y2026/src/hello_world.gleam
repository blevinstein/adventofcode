import argv
import gleam/io
import gleam/string

pub fn main() -> Nil {
  io.println("Hello, world!")
  io.println("Arguments: " <> string.inspect(argv.load().arguments))
}
