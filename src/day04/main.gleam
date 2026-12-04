// Run with
// gleam run -m day04/main
import gleam/bit_array
import gleam/bool
import gleam/function
import gleam/int
import gleam/list
import gleam/result
import gleam/set.{type Set}
import gleam/string
import simplifile

/// barcode may contain "?"
fn pattern_is_valid(barcode: String, pattern: String) -> Bool {
  assert pattern |> string.split("") |> list.all(fn(a) { a != "?" })
  assert 0 < { pattern |> string.length }
  assert 0 < { barcode |> string.length }
  let assert Ok(factor) =
    string.length(barcode) |> int.floor_divide(string.length(pattern))
  let long_pattern = string.repeat(pattern, factor + 1)
  // echo long_pattern

  list.map2(
    barcode |> string.split(""),
    long_pattern |> string.split(""),
    fn(b, p) { b == p || b == "?" },
  )
  |> list.all(fn(a) { a })
}

/// Check if any permutation of pattern matches barcode
fn check_permutations(
  barcode: String,
  pattern: List(String),
) -> Result(String, Nil) {
  pattern
  |> list.permutations
  |> list.fold(Error(Nil), fn(acc, new_pattern) {
    case pattern_is_valid(barcode, new_pattern |> string.concat) {
      True -> Ok(new_pattern |> string.concat)
      _ -> {
        // echo #(barcode, new_pattern)
        acc
      }
    }
  })
}

fn expand_pattern(
  pattern: List(String),
  unique_characters: List(String),
) -> List(List(String)) {
  unique_characters
  |> list.map(fn(char) { [char, ..pattern] })
}

fn generate_pattern(
  barcode: String,
  pattern: List(String),
  _exclude_length: List(Int),
  _min_length: Int,
  remaining_length: Int,
) -> Result(String, Nil) {
  use <- bool.guard(
    when: barcode == string.repeat("?", string.length(barcode)),
    return: Ok("a"),
  )

  let unique_characters =
    barcode
    |> string.split("")
    |> list.unique
    |> set.from_list
    |> set.drop(["?"])
    |> set.to_list

  let pattern = case pattern |> list.length == 0 {
    True -> unique_characters
    _ -> pattern
  }

  case check_permutations(barcode, pattern) {
    Ok(answer) -> Ok(answer)
    Error(_) -> {
      case remaining_length {
        0 -> Error(Nil)
        _ ->
          pattern
          |> fn(a) {
            // echo #(
            //   remaining_length,
            //   pattern,
            //   expand_pattern(pattern, unique_characters),
            // )
            expand_pattern(a, unique_characters)
          }
          |> list.fold(Error(Nil), fn(acc, new_pattern) {
            case
              generate_pattern(
                barcode,
                new_pattern,
                [],
                -1,
                { new_pattern |> list.length }
                  - { barcode |> string.length }
                  ,
              )
            {
              Ok(answer) -> Ok(answer)
              _ -> acc
            }
          })
      }
    }
  }
}

fn solve_barcode(input: String) -> Int {
  case generate_pattern(input, [], [], 0, input |> string.length) {
    Ok(p) -> p |> string.length
    Error(_) -> {
      panic as "No solution for " <> input
      -1
    }
  }
}

pub fn main() {
  let filename = "src/day04/day04_input.txt"
  // Read file
  let input =
    simplifile.read(filename)
    |> result.unwrap("")
    |> string.split("\n")
    |> list.map(string.trim)

  // let example1 = "rgbrgbrgbr"
  // echo solve_barcode(example1)
  // assert solve_barcode(example1) == 3

  // echo expand_pattern(["a", "s", "d"], ["f", "g"])

  // panic as "asd"

  [
    #("vbboy?o", 7),
    #("rgbrgbrgbr", 3),
    #("?rv", 2),
    #("o??v???y", 5),
    #("??bg?v??", 4),
    #("??b?????", 1),
    #("???", 1),
  ]
  |> list.each(fn(a) {
    let #(example, solution) = a
    let my_solution =
      generate_pattern(example, [], [], 0, example |> string.length)
    let my_solution_length = my_solution |> result.unwrap("") |> string.length
    echo #(example, my_solution, my_solution_length, solution)
    assert my_solution_length == solution
  })

  let solution_part1 =
    input
    |> list.index_map(fn(row, index) {
      echo #(index, row)
      solve_barcode(row)
    })
    |> int.sum
  echo solution_part1
}
