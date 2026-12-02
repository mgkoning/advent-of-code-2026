import gleam/dict
import gleam/int
import gleam/io
import gleam/list
import gleam/result
import gleam/string

pub fn day01(input: String) -> Nil {
  let sorted_by_occurrence =
    string.split(input, "\n")
    |> list.map(int.parse)
    |> result.values
    |> list.group(by: fn(x) { x })
    |> dict.to_list
    |> list.sort(by: fn(a, b) {
      let #(_, va) = a
      let #(_, vb) = b
      int.compare(list.length(va), list.length(vb))
    })
    |> list.map(fn(x) {
      let #(k, _) = x
      k
    })
  let assert Ok(part1) =
    sorted_by_occurrence
    |> list.reverse
    |> list.take(3)
    |> list.reduce(fn(a, b) { a * b })

  io.println("Part 1: " <> int.to_string(part1))

  let assert Ok(part2) =
    sorted_by_occurrence
    |> list.take(3)
    |> list.reduce(fn(a, b) { a * b })
  io.println("Part 2: " <> int.to_string(part2))
}
