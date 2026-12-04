import gleam/string

pub fn lines(input: String) -> List(String) {
  string.split(input, "\n")
}

pub fn chars(input: String) -> List(String) {
  string.to_graphemes(input)
}
