import gleam/int
import gleam/io
import gleam/list
import gleam/pair
import gleam/set
import gleam/string

type Coord =
  #(Int, Int)

pub fn day03(input: String) -> Nil {
  let trees = tree_locations(input)
  let assert Ok(max_x) =
    trees
    |> set.to_list
    |> list.map(pair.first)
    |> list.max(int.compare)
  let assert Ok(max_y) =
    trees
    |> set.to_list
    |> list.map(pair.second)
    |> list.max(int.compare)
  let to_check =
    make_range(0, max_x)
    |> list.flat_map(fn(x) {
      make_range(0, max_y)
      |> list.map(fn(y) { #(x, y) })
    })
  let result_p1 =
    to_check
    |> list.map(fn(t) { count_artificial(t, trees, max_x, max_y, squares_p1) })
    |> list.fold(0, int.add)
  io.println("Part 1: " <> int.to_string(result_p1))
  let result_p2 =
    to_check
    |> list.map(fn(t) { count_artificial(t, trees, max_x, max_y, squares_p2) })
    |> list.fold(0, int.add)
  io.println("Part 2: " <> int.to_string(result_p2))
}

fn count_artificial(
  loc: Coord,
  trees: set.Set(Coord),
  max_x: Int,
  max_y: Int,
  calc_squares: fn(Coord, Int) -> List(List(Coord)),
) -> Int {
  let #(x, y) = loc
  let max_side = int.min(max_x - x, max_y - y)
  make_range(1, max_side + 1)
  |> list.map(fn(side) {
    calc_squares(loc, side)
    |> list.count(fn(corners) {
      corners |> list.all(fn(p) { set.contains(trees, p) })
    })
  })
  |> list.fold(0, int.add)
}

fn squares_p1(loc: Coord, side: Int) -> List(List(Coord)) {
  squares(loc, side, 0)
}

fn squares_p2(loc: Coord, side: Int) -> List(List(Coord)) {
  squares(loc, side, side - 1)
}

fn squares(loc: Coord, side: Int, max_rot: Int) -> List(List(Coord)) {
  let #(x, y) = loc
  make_range(0, int.min(side, max_rot + 1))
  |> list.map(fn(rot) {
    [
      #(x + rot, y),
      #(x + side, y + rot),
      #(x, y + side - rot),
      #(x + side - rot, y + side),
    ]
  })
}

fn make_range(from, to) {
  int.range(from, to, [], list.prepend)
  |> list.reverse
}

fn tree_locations(input: String) -> set.Set(Coord) {
  input
  |> lines
  |> list.index_map(fn(line, y) {
    line
    |> chars
    |> list.index_map(fn(c, x) { #(#(x, y), c) })
  })
  |> list.flatten
  |> list.filter(fn(entry) {
    let #(_, c) = entry
    c == "#"
  })
  |> list.map(pair.first)
  |> set.from_list
}

fn lines(input: String) -> List(String) {
  string.split(input, "\n")
}

fn chars(input: String) -> List(String) {
  string.to_graphemes(input)
}
