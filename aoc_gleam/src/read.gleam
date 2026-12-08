import gleam/int
import gleam/string

pub fn lines(input: String) -> List(String) {
  string.split(input, "\n")
}

pub fn words(input: String) -> List(String) {
  string.split(input, on: " ")
}

pub fn chars(input: String) -> List(String) {
  string.to_graphemes(input)
}

pub fn force_int(input: String) -> Int {
  let assert Ok(val) = int.parse(input)
  val
}
