import gleam/dict
import gleam/int
import gleam/io
import gleam/list
import gleam/order
import gleam/string

pub fn day02(input: String) -> Nil {
  // first translate the program to numerical representation, starting at 1 for 'r'
  let waypoint_index =
    string.to_graphemes("roygbv")
    |> list.index_map(fn(x, i) { #(x, i + 1) })
    |> dict.from_list

  let program =
    input
    |> string.trim
    |> string.to_graphemes
    |> list.map(fn(wp) {
      let assert Ok(i) = dict.get(waypoint_index, wp)
      i
    })

  io.println("Part 1: " <> int.to_string(part1(program)))
  io.println("Part 2: " <> int.to_string(part2(program)))
}

fn part1(program: List(Int)) -> Int {
  let #(_, dist) =
    program
    |> list.fold(#(1, 0), fn(acc, curr) {
      let #(prev, dist) = acc
      #(curr, dist + get_dist(prev, curr))
    })
  dist
}

fn part2(program: List(Int)) -> Int {
  // sort all the waypoints in descending order, except 'r' which should be first,
  // since the robot starts at 'r' and moving to the same type of waypoint is furthest.
  let rearranged =
    program
    |> list.sort(by: fn(a, b) {
      int.compare(sort_idx(a), sort_idx(b))
      |> order.negate
    })
  part1(rearranged)
}

fn sort_idx(v) {
  case v {
    1 -> 7
    n -> n
  }
}

fn get_dist(from, to) -> Int {
  case to - from {
    m if m < 1 -> m + 6
    m -> m
  }
}
