import gleam/dict.{type Dict}
import gleam/int
import gleam/io
import gleam/list
import gleam/pair
import gleam/result
import gleam/string
import read

type Coord =
  #(Int, Int)

type Direction =
  #(Int, Int)

type Wire =
  #(String, String)

const known_coords = [#(47, 30), #(29, 59), #(56, 35)]

pub fn day06(input: String) -> Nil {
  let connections = read_connections(input)
  let grid = build_grid(connections)

  io.println("Part 1: " <> find_center(grid))

  io.println("Part 2: " <> part2(grid, known_coords, "2026"))
}

fn find_center(grid: Dict(String, Coord)) -> String {
  let assert Ok(max_x) =
    grid |> dict.values |> list.map(pair.first) |> list.max(int.compare)
  let assert Ok(max_y) =
    grid |> dict.values |> list.map(pair.second) |> list.max(int.compare)
  let assert Ok(#(center, _)) =
    grid
    |> dict.to_list
    |> list.find(fn(p) { pair.second(p) == #(max_x / 2, max_y / 2) })
  center
}

fn part2(
  grid: Dict(String, Coord),
  known_coords: List(Coord),
  light: String,
) -> String {
  let assert [coord1, coord2, coord3] = known_coords
  let flipped_grid = dict.map_values(grid, fn(_, v) { flip_vert(v) })
  let orientations =
    [
      grid,
      ..list.scan([0, 1, 2], grid, fn(grid, _) {
        dict.map_values(grid, fn(_, v) { turn_right(v) })
      })
    ]
    |> list.append([
      flipped_grid,
      ..list.scan([0, 1, 2], flipped_grid, fn(grid, _) {
        dict.map_values(grid, fn(_, v) { turn_right(v) })
      })
    ])

  let assert Ok(oriented_grid) =
    orientations
    |> list.map(fn(g) {
      let delta = diff(coord1, force_get(g, "1"))
      dict.map_values(g, fn(_, v) { add(v, delta) })
    })
    |> list.find(fn(g) {
      coord2 == force_get(g, "2") && coord3 == force_get(g, "3")
    })

  let assert Ok(result) =
    oriented_grid
    |> dict.get(light)
    |> result.map(fn(c) {
      int.to_string(pair.first(c)) <> "," <> int.to_string(pair.second(c))
    })
  result
}

fn build_grid(connections: List(Wire)) -> Dict(String, Coord) {
  let connection_map =
    connections
    |> list.group(pair.first)
    |> dict.map_values(fn(_, v) { v |> list.map(pair.second) })
  let assert Ok(#(first_corner, _)) =
    connection_map
    |> dict.to_list
    |> list.find(fn(p) { p |> pair.second |> list.length() == 2 })
  let origin = #(first_corner, #(0, 0))
  // pick a corner and a direction, and build the connections in a spiral
  build_grid_step(
    first_corner,
    #(1, 0),
    dict.from_list([origin]),
    connection_map,
  )
}

fn build_grid_step(
  from: String,
  direction: #(Int, Int),
  grid: Dict(String, Coord),
  connection_map: Dict(String, List(String)),
) -> Dict(String, Coord) {
  let available =
    force_get(connection_map, from)
    |> list.filter(fn(light) { !dict.has_key(grid, light) })
  let from_coord = force_get(grid, from)
  case available {
    [] -> grid
    [next] -> {
      let new_dir = turn_right(direction)
      let next_coord = add(from_coord, new_dir)
      build_grid_step(
        next,
        new_dir,
        dict.insert(grid, next, next_coord),
        connection_map,
      )
    }
    [_, _] -> {
      let next_coord = add(from_coord, direction)
      let connected_neighbor = next_coord |> add(turn_left(direction))
      let assert Ok(next) =
        available
        |> list.find(fn(n) {
          is_edge(n, connection_map)
          || list.any(force_get(connection_map, n), fn(neighbor) {
            dict.get(grid, neighbor) == Ok(connected_neighbor)
          })
        })
      build_grid_step(
        next,
        direction,
        dict.insert(grid, next, next_coord),
        connection_map,
      )
    }
    _ -> panic as "Did not expect more than 2 available connections"
  }
}

fn add(c: Coord, dir: Direction) -> Coord {
  let #(cx, cy) = c
  let #(dx, dy) = dir
  #(cx + dx, cy + dy)
}

fn diff(a: Coord, b: Coord) -> Coord {
  let #(ax, ay) = a
  let #(bx, by) = b
  #(ax - bx, ay - by)
}

fn flip_vert(c) {
  let #(x, y) = c
  #(-x, y)
}

fn turn_right(dir: Direction) -> Direction {
  let #(x, y) = dir
  #(-y, x)
}

fn turn_left(dir: Direction) -> Direction {
  let #(x, y) = dir
  #(y, -x)
}

fn is_edge(id, connection_map) {
  case dict.get(connection_map, id) {
    Ok(v) -> list.length(v) < 4
    _ -> False
  }
}

fn read_connections(input) -> List(Wire) {
  input
  |> read.lines
  |> list.flat_map(fn(line) {
    let assert [from, to] = line |> string.split("-")
    let tos = to |> string.split(",")
    tos |> list.flat_map(fn(to) { [#(from, to), #(to, from)] })
  })
}

fn force_get(d, k) {
  let assert Ok(val) = dict.get(d, k)
  val
}
