// Run with
// gleam run -m day05/main
import gleam/int
import gleam/list
import gleam/result
import gleam/set.{type Set}
import gleam/string
import simplifile

fn keep_below_10k(old_number: Int, new_number: Int) {
  case new_number < 10_000 {
    True -> new_number
    False -> old_number
  }
}

fn calculate_number(number: Int, op: String) -> Int {
  case op, int.parse(op) {
    _, Ok(n) -> {
      keep_below_10k(number, number * 10 + n)
    }

    "oct", _ ->
      case int.to_base8(number) |> int.parse {
        Ok(n) -> keep_below_10k(number, n)
        _ -> panic as "unparseable"
      }

    "bksp", _ -> number / 10

    "*" <> mul, _ ->
      case int.parse(mul) {
        Ok(n) -> keep_below_10k(number, number * n)
        _ -> panic as "unparseable"
      }

    "/" <> div, _ ->
      case int.parse(div) {
        Ok(n) -> number / n
        _ -> panic as "unparseable"
      }

    replace, _ ->
      case replace |> string.split("->") {
        [a, b] ->
          case number |> int.to_string |> string.replace(a, b) |> int.parse {
            Ok(n) -> n
            _ -> panic as "unparseable"
          }

        _ -> panic as "unparseable"
      }
  }
}

fn recurse(
  current_number: Int,
  set_of_numbers: Set(Int),
  to_choose_from: List(String),
  repeat: Int,
  keep_trying: Bool,
) -> Set(Int) {
  case set_of_numbers |> set.contains(current_number), repeat, keep_trying {
    True, _, False -> set_of_numbers
    _, 0, _ -> set_of_numbers
    _, _, _ ->
      to_choose_from
      |> list.fold(set_of_numbers, fn(acc, op) {
        let new_number = calculate_number(current_number, op)
        recurse(
          new_number,
          acc |> set.insert(current_number),
          to_choose_from,
          repeat - 1,
          keep_trying,
        )
        |> set.insert(new_number)
      })
  }
}

pub fn main() {
  let filename = "src/day05/day05_input.txt"
  // Read file
  let input = simplifile.read(filename) |> result.unwrap("")
  let options =
    input
    |> string.split(" ")
    |> list.map(fn(a) {
      a |> string.replace("[", "") |> string.replace("]", "") |> string.trim
    })

  let solution_part1 =
    recurse(0, set.new(), options, 3, True)
    |> set.to_list
    |> int.sum
  echo solution_part1
  assert solution_part1 == 15_355

  let solution_part2 =
    recurse(0, set.new(), options, -1, False)
    |> set.to_list
    |> int.sum
  echo solution_part2
  assert solution_part2 == 43_548_514
}
