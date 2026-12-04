import gleam/int
import gleam/list

pub fn range(from, to) {
  int.range(from, to, [], list.prepend)
  |> list.reverse
}
