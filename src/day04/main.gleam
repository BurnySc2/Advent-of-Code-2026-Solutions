// Run with
// gleam run -m day04/main
import gleam/bool
import gleam/deque.{type Deque}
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
  let factor = string.length(barcode) / string.length(pattern) + 1
  let long_pattern = string.repeat(pattern, factor)
  list.zip(barcode |> string.split(""), long_pattern |> string.split(""))
  |> list.all(fn(bp) {
    let #(b, p) = bp
    b == p || b == "?"
  })
}

fn get_unique_characters(barcode: String) -> List(String) {
  barcode
  |> string.split("")
  |> list.unique
  |> list.filter(fn(a) { a != "?" })
}

fn expand_pattern(
  patterns: List(String),
  unique_characters: List(String),
) -> List(List(String)) {
  unique_characters
  |> list.map(fn(char) { list.append(patterns, [char]) })
}

fn recurse(
  barcode: String,
  queue: Deque(List(String)),
  unique_characters: List(String),
) -> Result(String, Nil) {
  // Get new item from queue
  use item <- result.try(queue |> deque.pop_front)
  let #(pattern, new_queue) = item

  // Can this be removed?
  // use <- bool.guard(
  //   barcode |> string.length < pattern |> list.length,
  //   Error(Nil),
  // )

  // Check if item from queue matches barcode
  let result = pattern_is_valid(barcode, pattern |> string.concat)
  // Return when answer is found
  use <- bool.guard(result, Ok(pattern |> string.concat))

  // Append items to queue
  let new_queue =
    expand_pattern(pattern, unique_characters)
    |> list.fold(new_queue, fn(acc, pattern) { acc |> deque.push_back(pattern) })

  recurse(barcode, new_queue, unique_characters)
}

fn solve_barcode(input: String) -> Int {
  // Skip only question marks
  use <- bool.guard(
    when: input == string.repeat("?", string.length(input)),
    return: 1,
  )

  case
    recurse(
      input,
      deque.from_list(get_unique_characters(input) |> list.map(fn(a) { [a] })),
      get_unique_characters(input),
    )
  {
    Ok(p) -> p |> string.length
    _ -> panic as { "No solution for " <> input }
  }
}

fn solve_part1(input: List(String)) {
  input
  |> list.index_map(fn(row, index) {
    echo #(index, row)
    solve_barcode(row)
  })
  |> int.sum
}

pub fn main() {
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
    let my_solution_length = solve_barcode(example)
    echo #(example, my_solution_length, solution)
    assert my_solution_length == solution
  })

  let solution_part1 = solve_part1(input)
  echo solution_part1
  assert solution_part1 == 8135
}
