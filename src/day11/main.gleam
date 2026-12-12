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

pub type Condition {
  NoCondition
  MoreThan
  LessThan
}

// Action line example: "1234 - acc" or "acc + -345"
fn apply_action(action: Action, acc: Int, number: Int) {
  case action {
    Add -> acc + number
    Subtract -> number - acc
  }
}

/// Parse input line
fn parse_instruction(line: String) -> #(Condition, Int, Action, Int) {
  let line = line |> string.drop_start("acc = " |> string.length)

  let parse_action = fn(action_unparsed: String) -> #(Action, Int) {
    case action_unparsed {
      "acc + " <> number -> #(Add, number |> int.parse |> result.unwrap(-1))
      number -> #(
        Subtract,
        number
          |> string.drop_end(" - acc" |> string.length)
          |> int.parse
          |> result.unwrap(-1),
      )
    }
  }

  // Condition example: "acc > 1234" or "acc < 5678"
  let parse_condition = fn(condition: String) -> #(Condition, Int) {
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
    [action_unparsed, condition_unparsed] -> {
      let #(action, action_number) = parse_action(action_unparsed)
      let #(condition, condition_number) = parse_condition(condition_unparsed)

      #(condition, condition_number, action, action_number)
    }
    [action_unparsed] -> {
      let #(action, action_number) = parse_action(action_unparsed)
      #(NoCondition, -1, action, action_number)
    }
    _ -> panic
  }
}

fn solve_part1(input: List(String)) -> Int {
  use acc, row <- list.fold(input, 2026)
  let #(condition, condition_number, action, action_number) =
    parse_instruction(row)
  case condition {
    NoCondition -> apply_action(action, acc, action_number)
    MoreThan if acc > condition_number ->
      apply_action(action, acc, action_number)
    LessThan if acc < condition_number ->
      apply_action(action, acc, action_number)
    _ -> acc
  }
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
