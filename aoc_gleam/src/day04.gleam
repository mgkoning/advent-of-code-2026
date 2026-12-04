import gleam/int
import gleam/io
import gleam/list
import gleam/option
import gleam/string
import iterators
import read

pub fn day04(input: String) -> Nil {
  let barcodes =
    input
    |> string.trim
    |> read.lines
    |> list.map(read.chars)
  let total_instr =
    barcodes
    |> list.map(min_instr)
    |> list.fold(0, int.add)
  io.println("Part 1: " <> int.to_string(total_instr))
  let part2 = input |> string.replace("\n", "") |> read.chars |> min_instr
  io.println("Part 2: " <> int.to_string(part2))
}

fn min_instr(barcode: List(String)) -> Int {
  let assert option.Some(size) =
    iterators.naturals(1)
    |> iterators.take(list.length(barcode))
    |> iterators.find(fn(chunk_size) {
      barcode
      |> list.sized_chunk(chunk_size)
      |> list.transpose
      |> list.all(fn(digits) {
        let different =
          digits
          |> list.filter(fn(c) { c != "?" })
          |> list.unique
          |> list.length
        different < 2
      })
    })
  size
}
