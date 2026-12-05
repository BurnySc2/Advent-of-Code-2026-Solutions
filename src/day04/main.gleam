// Run with
// gleam run -m day04/main
import gleam/bit_array
import gleam/bool
import gleam/deque
import gleam/function
import gleam/int
import gleam/list
import gleam/result
import gleam/set.{type Set}
import gleam/string
import simplifile

/// barcode may contain "?"
fn pattern_is_valid(barcode: String, pattern: String) -> Bool {
  // assert pattern |> string.split("") |> list.all(fn(a) { a != "?" })
  // assert 0 < { pattern |> string.length }
  // assert 0 < { barcode |> string.length }
  let factor = { string.length(barcode) / string.length(pattern) } + 1
  let long_pattern = string.repeat(pattern, factor)

  list.map2(
    barcode |> string.split(""),
    long_pattern |> string.split(""),
    fn(b, p) { #(b, p) },
  )
  |> list.all(fn(bp) {
    let #(b, p) = bp
    b == p || b == "?"
  })
}

/// Check if any permutation of pattern matches barcode
fn check_permutations(
  barcode: String,
  pattern: List(String),
) -> Result(String, Nil) {
  pattern
  |> list.permutations
  |> list.fold(Error(Nil), fn(acc, new_pattern) {
    use <- bool.guard(acc |> result.is_ok, acc)

    case pattern_is_valid(barcode, new_pattern |> string.concat) {
      True -> {
        echo #(barcode, new_pattern)
        Ok(new_pattern |> string.concat)
      }
      _ -> {
        echo #(barcode, new_pattern)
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

fn get_unique_characters(barcode: String) -> List(String) {
  barcode
  |> string.split("")
  |> list.unique
  |> set.from_list
  |> set.drop(["?"])
  |> set.to_list
}

fn generate_pattern(
  barcode: String,
  pattern: List(String),
  unique_characters: List(String),
  _exclude_length: List(Int),
  _min_length: Int,
  _remaining_length: Int,
) -> Result(String, Nil) {
  use <- bool.guard(
    when: barcode == string.repeat("?", string.length(barcode)),
    return: Ok("a"),
  )

  case check_permutations(barcode, pattern) {
    Ok(answer) -> Ok(answer)
    Error(_) -> {
      use <- bool.guard(
        string.length(barcode) == list.length(pattern),
        Error(Nil),
      )

      let new_patterns = expand_pattern(pattern, unique_characters)
      echo #(barcode, new_patterns)

      let solution =
        new_patterns
        |> list.fold(Error(Nil), fn(acc, new_pattern) {
          use <- bool.guard(acc |> result.is_ok, acc)

          case
            generate_pattern(
              barcode,
              new_pattern,
              unique_characters,
              [],
              -1,
              -1,
            )
          {
            Ok(answer) -> Ok(answer)
            _ -> acc
          }
        })
      solution
    }
  }
}

fn solve_barcode(input: String) -> Int {
  case
    generate_pattern(
      input,
      get_unique_characters(input),
      get_unique_characters(input),
      [],
      0,
      input |> string.length,
    )
  {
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
    // #("vbboy?o", 7),
    // #("rgbrgbrgbr", 3),
    // #("?rv", 2),
    // #("o??v???y", 5),
    // #("??bg?v??", 4),
    // #("??b?????", 1),
    // #("???", 1),
    #("cbbaa", 5),
  ]
  |> list.each(fn(a) {
    let #(example, solution) = a
    let my_solution =
      generate_pattern(
        example,
        get_unique_characters(example),
        get_unique_characters(example),
        [],
        0,
        example |> string.length,
      )
    let my_solution_length = my_solution |> result.unwrap("") |> string.length
    echo #(example, my_solution, my_solution_length, solution)
    assert my_solution_length == solution
  })

  panic as "asd"

  let solution_part1 =
    input
    |> list.index_map(fn(row, index) {
      echo #(index, row)
      solve_barcode(row)
    })
    |> int.sum
  echo solution_part1
}
