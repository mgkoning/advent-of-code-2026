import day01
import day02
import day03
import simplifile

pub fn main() -> Nil {
  // let assert Ok(input) = simplifile.read("../input/day01.txt")
  // day01.day01(input)
  // let assert Ok(input) = simplifile.read("../input/day02.txt")
  // day02.day02(input)
  let assert Ok(input) = simplifile.read("../input/day03.txt")
  day03.day03(input)
}
