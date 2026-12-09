// Run with
// gleam run -m day8/main
import gleam/dict.{type Dict}
import gleam/int
import gleam/list
import gleam/result
import gleam/string
import simplifile

pub type MyInput {
  MyInput(seed: String, pw_start: Int, pw_length: Int)
}

fn parse_input(input: List(String)) -> MyInput {
  case
    input
    |> list.map(fn(a) {
      case a {
        "Seed: " <> seed -> seed
        "Password start: " <> pw_start -> pw_start
        "Password length: " <> pw_length -> pw_length
        _ -> panic
      }
    })
  {
    [seed, start, length] ->
      MyInput(
        seed,
        start |> int.parse |> result.unwrap(-1),
        length |> int.parse |> result.unwrap(-1),
      )
    _ -> panic
  }
}

fn recurse(seed: String, step: Int, stop_length: Int) -> String {
  case stop_length < { seed |> string.length } {
    True -> seed
    False -> {
      let slice = seed |> string.slice(step - 1, step) |> string.reverse
      recurse(seed <> slice, step + 1, stop_length)
    }
  }
}

fn solve_part1(input: List(String)) -> String {
  let parsed = parse_input(input)
  let seed_with_min_length =
    recurse(parsed.seed, 1, parsed.pw_start + parsed.pw_length)
  seed_with_min_length |> string.slice(parsed.pw_start - 1, parsed.pw_length)
}

pub fn main() {
  let filename = "src/day08/day08_input.txt"
  // Read file
  let input =
    simplifile.read(filename) |> result.unwrap("") |> string.split("\n")

  let example1 =
    "Seed: abcde
    Password start: 60
    Password length: 8"
    |> string.split("\n")
    |> list.map(string.trim)

  let example1_solution = solve_part1(example1)
  echo example1_solution
  assert example1_solution == "dceacbed"

  let solution_part1 = solve_part1(input)
  echo solution_part1
}
