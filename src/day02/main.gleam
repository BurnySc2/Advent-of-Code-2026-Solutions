// Run with
// gleam run -m day02/main
import file_streams/file_stream
import file_streams/file_stream_error
import gleam/dict.{type Dict}
import gleam/list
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

fn lookup() -> Dict(String, Int) {
  {
    "roygbv"
    |> string.split("")
    |> list.map_fold(6, fn(acc, a) {
      #(
        case 6 <= acc {
          True -> acc - 6 + 1
          False -> acc + 1
        },
        #(a, acc),
      )
    })
  }.1
  // {"r": 0, "o": 1, ...}
  |> dict.from_list
}

fn diff(char1: String, char2: String) -> Int {
  let assert Ok(v1) = lookup() |> dict.get(char1)
  let assert Ok(v2) = lookup() |> dict.get(char2)
  v2 - v1
}

fn solve(input: String, start: String, distance: Int) -> Int {
  case input |> string.first {
    // Input string empty
    Error(_) -> distance
    Ok(current) -> {
      let new_distance = case diff(start, current) {
        delta if delta <= 0 -> delta + 6
        delta -> delta
      }
      solve(input |> string.drop_start(1), current, distance + new_distance)
    }
  }
}

fn solve_start(input: String) -> Int {
  solve(input, "r", 0)
}

fn solve_part2(input: String) -> Int {
  {
    "rvbgyo"
    |> string.split("")
    |> list.fold(#("r", 0), fn(acc, k) {
      input
      |> string.split("")
      |> list.count(fn(a) { a == k })
      |> fn(char_count) {
        case k {
          _ if char_count == 0 -> acc
          _ -> #(k, acc.1 - diff(k, acc.0) + char_count * 6)
        }
      }
    })
  }.1
}

pub fn main() {
  let filename = "src/day02/day02_input.txt"
  // Read file
  let assert Ok(stream) = file_stream.open_read(filename)
  let lines = stream |> read_all_lines([])
  let assert Ok(robot_input) = lines |> list.first

  assert solve_start("obbvb") == 16
  assert solve_start("roygbv") == 11
  assert solve_start("vbgyor") == 30
  assert solve_start("vvvvvv") == 35
  // Solution part 1
  echo solve_start(robot_input)

  assert solve_part2("rybryb") == 32
  assert solve_part2("vrvbvg") == 33
  assert solve_part2("groovyyoyo") == 55
  assert solve_part2("roygbvroygbvroygbv") == 103
  // Solution part 2
  echo solve_part2(robot_input)
}
