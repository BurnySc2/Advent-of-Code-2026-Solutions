// Run with
// gleam run -m day04/main
import gleam/bool
import gleam/int
import gleam/list
import gleam/result
import gleam/string
import iv
import simplifile

/// Second param is False if there is no pattern for length
fn get_pattern_for_length(
  barcode: List(String),
  pattern_length: Int,
) -> #(List(String), Bool) {
  let solution =
    barcode
    |> list.index_fold(
      // Set initial acc to be barcode[:patetrn_length]
      #(iv.from_list(barcode |> list.take(pattern_length)), False),
      fn(acc, barcode_char, index) {
        // Early return when barcode_index < pattern_length
        use <- bool.guard(index < pattern_length, acc)
        // Early return if already invalid
        use <- bool.guard(acc.1, acc)
        let index_modulo = index % pattern_length
        let char = acc.0 |> iv.get_or_default(index_modulo, "?")
        case char, barcode_char {
          // Replace "?" with new character
          "?", _ -> #(acc.0 |> iv.try_set(index_modulo, barcode_char), acc.1)
          // If current barcode character is "?", continue
          _, "?" -> acc
          // Current multiple index doesn't match character
          _, _ if char != barcode_char -> #(acc.0, True)
          _, _ -> acc
        }
      },
    )
  #(solution.0 |> iv.to_list, solution.1)
}

fn get_first_valid_pattern_length(barcode: List(String)) -> Int {
  use acc, i <- int.range(1, { barcode |> list.length } + 1, -1)
  use <- bool.guard(acc != -1, acc)
  case get_pattern_for_length(barcode, i) {
    #(_, True) -> acc
    #(solution, False) -> {
      echo solution |> string.concat
      i
    }
  }
}

fn solve_part1(input: List(String)) {
  input
  |> list.map(fn(barcode) {
    get_first_valid_pattern_length(barcode |> string.split(""))
  })
  |> int.sum
}

pub fn main() {
  let example_filename = "src/day04/day04_example.txt"
  // Read file
  let example_input =
    simplifile.read(example_filename)
    |> result.unwrap("")
    |> string.split("\n")
    |> list.map(string.trim)

  let filename = "src/day04/day04_input.txt"
  // Read file
  let input =
    simplifile.read(filename)
    |> result.unwrap("")
    |> string.split("\n")
    |> list.map(string.trim)

  [
    #("vbboy?o", 7),
    #("rgbrgbrgbr", 3),
    #("?rv", 2),
    #("o??v???y", 5),
    #("??bg?v??", 4),
    #("??b?????", 1),
    #("???", 1),
    #("cbbaa", 5),
  ]
  |> list.each(fn(a) {
    let #(example, solution) = a
    let my_solution_length = solve_part1([example])
    assert my_solution_length == solution
  })

  let solution_part1 = solve_part1(input)
  echo solution_part1
  assert solution_part1 == 8135

  let solution_example_part2 = solve_part1([example_input |> string.concat])
  echo solution_example_part2
  assert solution_example_part2 == 16

  let solution_part2 = solve_part1([input |> string.concat])
  echo solution_part2
  assert solution_part2 == 1782
}
