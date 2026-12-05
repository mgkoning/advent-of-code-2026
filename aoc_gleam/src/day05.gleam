import funtil
import gleam/int
import gleam/io
import gleam/list
import gleam/set
import gleam/string
import read

type Button {
  Bksp
  Oct
  Times(Int)
  Divide(Int)
  Swap(String, String)
  Val(Int)
}

pub fn day05(input: String) -> Nil {
  let buttons = read_buttons(input)

  let part1 =
    all_reachable(buttons, 3)
    |> set.fold(0, int.add)
  io.println("Part 1: " <> int.to_string(part1))
  let part2 =
    // 14 is enough for my input, from this point no extra values are added
    // should probably be rewritten to build up from 0 so we can detect when to stop
    all_reachable(buttons, 14)
    |> set.fold(0, int.add)
  io.println("Part 2: " <> int.to_string(part2))
}

fn all_reachable(buttons: List(Button), max_steps: Int) -> set.Set(Int) {
  let start = set.from_list([0])
  let seen = set.new()
  let step =
    funtil.fix2(fn(step, steps, state) {
      case steps {
        n if n < 1 -> state
        n -> {
          let #(prev, _) as state = step(n - 1, state)
          prev
          |> set.fold(state, fn(state, v) {
            let #(_, seen) = state
            buttons
            |> list.filter(fn(b) { !set.contains(seen, #(v, b)) })
            |> list.fold(state, fn(state, b) {
              let #(vals, seen) = state
              let new_possible = case eval(v, b) {
                n if n < 10_000 -> set.insert(vals, n)
                _ -> vals
              }
              #(new_possible, set.insert(seen, #(v, b)))
            })
          })
        }
      }
    })
  let #(result, _) = step(max_steps, #(start, seen))
  result
}

fn eval(val: Int, press: Button) -> Int {
  case press {
    Bksp -> val / 10
    Val(a) -> val * 10 + a
    Times(a) -> val * a
    Divide(a) -> val / a
    Oct -> val |> int.to_base8 |> read.force_int
    Swap(a, b) ->
      val
      |> int.to_string
      |> string.replace(a, b)
      |> read.force_int
  }
}

fn read_buttons(input: String) -> List(Button) {
  input
  |> string.split("] [")
  |> list.map(fn(s) { s |> string.replace("[", "") |> string.replace("]", "") })
  |> list.map(fn(b) {
    let assert Ok(button) = case string.to_graphemes(b) {
      ["b", ..] -> Ok(Bksp)
      ["o", ..] -> Ok(Oct)
      [a] -> Ok(Val(read.force_int(a)))
      ["/", a] -> Ok(Divide(read.force_int(a)))
      ["*", a] -> Ok(Times(read.force_int(a)))
      [a, "-", ">", b] -> Ok(Swap(a, b))
      _ -> Error(Nil)
    }
    button
  })
}
