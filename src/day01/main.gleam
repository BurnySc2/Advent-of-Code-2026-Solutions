// Run with
// gleam run -m day01/main
import file_streams/file_stream
import file_streams/file_stream_error
import gleam/dict
import gleam/int
import gleam/list
import gleam/option
import gleam/result
import gleam/string

fn read_all_lines(
  stream: file_stream.FileStream,
  list: List(String),
) -> List(String) {
  case file_stream.read_line(stream) {
    Ok(line) -> {
      read_all_lines(stream, [line |> string.trim, ..list])
    }
    Error(file_stream_error.Eof) -> list |> list.reverse
    Error(_err) -> list |> list.reverse
  }
}

pub fn main() {
  let filename = "src/day01/day01_input.txt"
  // Read file
  let assert Ok(stream) = file_stream.open_read(filename)
  let lines = stream |> read_all_lines([])

  // Count occurences
  let increment = fn(x) { option.unwrap(x, 0) + 1 }
  let count =
    lines
    |> list.fold(dict.new(), fn(acc, i) { acc |> dict.upsert(i, increment) })

  // To ordered list, descending
  let most_to_least =
    count
    |> dict.to_list
    |> list.sort(fn(a, b) { int.compare(b.1, a.1) })
    |> list.map(fn(a) { a.0 })

  let product_of_strings = fn(numbers: List(String)) -> Int {
    // Convert to int, calculate the product
    numbers
    |> list.map(fn(a) { a |> int.parse |> result.unwrap(0) })
    |> list.fold(1, fn(acc, a) { acc * a })
  }

  // Take first three
  let solution_part1 =
    most_to_least
    |> list.take(3)
    |> product_of_strings

  // Take last three
  let solution_part2 =
    most_to_least
    |> list.reverse
    |> list.take(3)
    |> product_of_strings

  echo solution_part1
  echo solution_part2
}
