import argv
import day01
import day02
import day03
import day04
import day05
import day06
import day07
import day08
import gleam/dict
import gleam/int
import gleam/io
import gleam/list
import gleam/string
import gleam/time/calendar
import gleam/time/timestamp
import simplifile

pub fn main() -> Nil {
  let day = case argv.load().arguments {
    [n] -> int.parse(n)
    _ -> {
      let #(calendar.Date(_, _, day), _) =
        timestamp.system_time()
        |> timestamp.to_calendar(calendar.local_offset())
      Ok(day)
    }
  }
  case day {
    Ok(day) -> run_puzzle(day)
    Error(_) ->
      io.println(
        "Please either supply a day number as an argument or no arguments",
      )
  }
}

fn run_puzzle(day: Int) -> Nil {
  case dict.get(puzzle_runners(), day) {
    Ok(runner) -> {
      let assert Ok(input) =
        simplifile.read("../input/day" <> digits2(day) <> ".txt")
      runner(string.trim(input))
    }
    Error(_) -> {
      io.println("Day not supported: " <> int.to_string(day))
    }
  }
}

fn puzzle_runners() {
  [
    day01.day01,
    day02.day02,
    day03.day03,
    day04.day04,
    day05.day05,
    day06.day06,
    day07.day07,
    day08.day08,
  ]
  |> list.index_map(fn(p, i) { #(i + 1, p) })
  |> dict.from_list
}

fn digits2(val: Int) {
  let prefix = case val {
    n if n < 10 -> "0"
    _ -> ""
  }
  prefix <> int.to_string(val)
}
