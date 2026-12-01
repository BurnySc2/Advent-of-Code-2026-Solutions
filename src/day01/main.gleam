// Run with
// gleam run -m day01/main
import file_streams/file_stream
import file_streams/file_stream_error
import gleam/dict
import gleam/int
import gleam/list
import gleam/option.{None, Some}
import gleam/result
import gleam/string

fn read_all_lines(
  stream: file_stream.FileStream,
  list: List(String),
) -> List(String) {
  case file_stream.read_line(stream) {
    Ok(line) -> {
      read_all_lines(stream, list |> list.append([line |> string.trim]))
    }
    Error(file_stream_error.Eof) -> list
    Error(_err) -> list
  }
}

pub fn main() {
  let filename = "src/day01/day01_input.txt"
  // Read file
  let assert Ok(stream) = file_stream.open_read(filename)
  let numbers_string = stream |> read_all_lines([])

  // Count occurences
  let increment = fn(x) {
    case x {
      Some(y) -> y + 1
      None -> 0
    }
  }
  let count =
    numbers_string
    |> list.fold(dict.new(), fn(acc, i) { acc |> dict.upsert(i, increment) })

  // To ordered list, descending
  let count_list =
    count |> dict.to_list |> list.sort(fn(a, b) { int.compare(b.1, a.1) })

  // Take first three, convert string to int, calculate the product
  let solution_part1 =
    count_list
    |> list.take(3)
    |> list.map(fn(a) { a.0 |> int.parse |> result.unwrap(0) })
    |> list.fold(1, fn(acc, a) { acc * a })

  // Take last three, convert string to int, calculate the product
  let solution_part2 =
    count_list
    |> list.reverse
    |> list.take(3)
    |> list.map(fn(a) { a.0 |> int.parse |> result.unwrap(0) })
    |> list.fold(1, fn(acc, a) { acc * a })

  echo solution_part1
  echo solution_part2
}
