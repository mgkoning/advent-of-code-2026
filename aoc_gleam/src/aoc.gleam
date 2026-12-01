import day01
import simplifile

pub fn main() -> Nil {
  let assert Ok(input) = simplifile.read("../input/day01.txt")
  day01.day01(input)
}
