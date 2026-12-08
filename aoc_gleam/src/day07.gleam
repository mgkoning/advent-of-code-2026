import gleam/dict.{type Dict}
import gleam/int
import gleam/io
import gleam/list
import gleam/string
import read

type Coord =
  #(Int, Int)

type Instruction {
  At(Coord)
  From(String, Coord)
  Halfway(String, String)
}

pub fn day07(input: String) -> Nil {
  let instructions = read_instructions(input)
  let #(x, y) = find("SHOVEL", instructions)
  io.println("Part 1: " <> int.to_string(x) <> "," <> int.to_string(y))
  let #(x, y) = find("X", instructions)
  io.println("Part 2: " <> int.to_string(x) <> "," <> int.to_string(y))
}

fn find(name: String, instructions: Dict(String, Instruction)) -> Coord {
  let #(c, _, _) = resolve(name, instructions, dict.new())
  c
}

fn resolve(
  name,
  instructions,
  cache,
) -> #(Coord, Dict(String, Instruction), Dict(String, Coord)) {
  case dict.get(instructions, name) {
    Ok(instr) -> {
      case instr {
        At(c) -> #(c, instructions, dict.insert(cache, name, c))
        From(n, d) -> {
          let #(neighbor, _, cache) = resolve(n, instructions, cache)
          let pos = add(neighbor, d)
          #(pos, instructions, dict.insert(cache, name, pos))
        }
        Halfway(a, b) -> {
          let #(loc_a, _, cache) = resolve(a, instructions, cache)
          let #(loc_b, _, cache) = resolve(b, instructions, cache)
          let pos =
            diff(loc_a, loc_b)
            |> halve
            |> add(loc_b)
          #(pos, instructions, dict.insert(cache, name, pos))
        }
      }
    }
    Error(_) -> {
      // find alternative instruction that hopefully is resolvable
      todo
    }
  }
}

fn add(a: Coord, b: Coord) -> Coord {
  let #(xa, ya) = a
  let #(xb, yb) = b
  #(xa + xb, ya + yb)
}

fn diff(a: Coord, b: Coord) -> Coord {
  let #(xa, ya) = a
  let #(xb, yb) = b
  #(xa - xb, ya - yb)
}

fn halve(c: Coord) -> Coord {
  let #(x, y) = c
  #(x / 2, y / 2)
}

fn read_instructions(input: String) -> Dict(String, Instruction) {
  input
  |> read.lines
  |> list.map(fn(line) {
    case read.words(line) {
      [x, "is", "at", loc] -> #(x, At(read_coord(loc)))
      [b, "is", dist, "from", a] -> #(b, From(a, read_coord(dist)))
      [z, "is", "between", x, "and", y] -> #(z, Halfway(x, y))
      _ -> panic as "unknown instruction"
    }
  })
  |> dict.from_list
}

fn read_coord(input: String) -> Coord {
  let assert [x, y] = string.split(input, on: ",")
  #(read.force_int(x), read.force_int(y))
}
