// Run with
// gleam run -m day11/main
import gleam/int
import gleam/list
import gleam/result
import gleam/string
import simplifile

pub type Action {
  Add
  Subtract
}

pub type Comparison {
  NoCondition
  MoreThan
  LessThan
}

/// Parse input line
fn parse_instruction(line: String, acc: Int) -> Int {
  let line = line |> string.drop_start("acc = " |> string.length)

  // Action line example: "1234 - acc" or "acc + -345"
  let apply_action = fn(action_unparsed: String, acc: Int) {
    let action = case action_unparsed {
      "acc + " <> number -> #(Add, number |> int.parse |> result.unwrap(-1))
      number -> #(
        Subtract,
        number
          |> string.drop_end(" - acc" |> string.length)
          |> int.parse
          |> result.unwrap(-1),
      )
    }
    case action {
      #(Add, number) -> acc + number
      #(Subtract, number) -> number - acc
    }
  }

  // Condition example: "acc > 1234" or "acc < 5678"
  let parse_condition = fn(condition: String) -> #(Comparison, Int) {
    case condition {
      "" -> #(NoCondition, -1)
      "acc > " <> number -> #(
        MoreThan,
        number |> int.parse |> result.unwrap(-1),
      )
      "acc < " <> number -> #(
        LessThan,
        number |> int.parse |> result.unwrap(-1),
      )
      _ -> panic
    }
  }

  case line |> string.split(" if ") {
    [action, condition_unparsed] -> {
      let #(condition, number) = parse_condition(condition_unparsed)

      case condition {
        NoCondition -> apply_action(action, acc)
        MoreThan if acc > number -> apply_action(action, acc)
        LessThan if acc < number -> apply_action(action, acc)
        _ -> acc
      }
    }
    [action] -> apply_action(action, acc)
    _ -> panic
  }
}

fn solve_part1(input: List(String)) -> Int {
  use acc, row <- list.fold(input, 2026)
  parse_instruction(row, acc)
}

pub fn main() {
  let example_filename = "src/day11/day11_example.txt"
  let example1 =
    simplifile.read(example_filename)
    |> result.unwrap("")
    |> string.split("\n")
    |> list.map(string.trim)

  let solution_example1 = solve_part1(example1)
  echo solution_example1
  assert solution_example1 == 3545

  let filename = "src/day11/day11_input.txt"
  // Read file
  let input =
    simplifile.read(filename)
    |> result.unwrap("")
    |> string.split("\n")
    |> list.map(string.trim)

  let solution_part1 = solve_part1(input)
  echo solution_part1
  assert solution_part1 == 87_339_902
}
