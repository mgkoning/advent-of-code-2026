import gleam/io
import gleam/list
import gleam/string
import read

type Params {
  Params(seed: String, start: Int, length: Int)
}

pub fn day08(input: String) -> Nil {
  let params = read_params(input)
  io.println("Part 1: " <> part1(params))
}

fn part1(params: Params) -> String {
  let size = params.start + params.length
  grow(string.to_graphemes(params.seed), 1, size)
  |> list.drop(params.start - 1)
  |> list.take(params.length)
  |> string.join("")
}

fn grow(word: List(String), n, size) -> List(String) {
  case list.length(word) {
    s if size < s -> word
    _ -> {
      let slice = word |> list.drop(n - 1) |> list.take(n) |> list.reverse
      word
      |> list.append(slice)
      |> grow(n + 1, size)
    }
  }
}

fn read_params(input: String) -> Params {
  let assert [seed, start, length] =
    input
    |> read.lines()
    |> list.map(fn(line) {
      let assert [_, val] = string.split(line, ": ")
      val
    })
  Params(seed:, start: read.force_int(start), length: read.force_int(length))
}
