// Run with
// gleam run -m day01/main
import file_streams/file_stream.{read_int32_le}
import file_streams/file_stream_error
import gleam/dict
import gleam/int
import gleam/io
import gleam/list.{Continue, Stop}
import gleam/option.{None, Some}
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

  // let assert Ok(number) = list.first(numbers_string)
  // io.println(number)
  // let assert Ok(output) =
  //   numbers_string
  //   // |> list.map(fn(a: Int) { int.to_string(a) })
  //   |> list.reduce(fn(acc, x) { acc <> ", " <> x })
  // io.println(output)
  // echo "hello"

  // let count: dict.Dict(String, Int) = dict.new()

  let increment = fn(x) {
    case x {
      Some(y) -> y + 1
      None -> 0
    }
  }

  // numbers_string
  // |> list.each(fn(i) { count |> dict.upsert(i, increment) })

  let count =
    numbers_string
    |> list.fold(dict.new(), fn(acc, i) { acc |> dict.upsert(i, increment) })

  let count_list =
    count |> dict.to_list |> list.sort(fn(a, b) { int.compare(b.1, a.1) })

  // echo count |> dict.to_list
  // echo count_list

  let top_three =
    count_list
    |> list.fold_until([], fn(acc, a) {
      case acc |> list.length < 3 {
        True -> Continue(acc |> list.append([a]))
        False -> Stop(acc)
      }
    })

  let solution_part1 =
    top_three
    |> list.fold(1, fn(acc, a) {
      let assert Ok(number) = a.0 |> int.parse
      acc * number
    })

  let bottom_three =
    count_list
    |> list.reverse
    |> list.fold_until([], fn(acc, a) {
      case acc |> list.length < 3 {
        True -> Continue(acc |> list.append([a]))
        False -> Stop(acc)
      }
    })

  let solution_part2 =
    bottom_three
    |> list.fold(1, fn(acc, a) {
      let assert Ok(number) = a.0 |> int.parse
      acc * number
    })

  echo solution_part1
  echo solution_part2
}
