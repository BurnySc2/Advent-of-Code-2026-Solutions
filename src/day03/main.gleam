// Run with
// gleam run -m day03/main
import file_streams/file_stream
import file_streams/file_stream_error
import gleam/int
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

fn is_tree(input: List(String), y: Int, x: Int) -> Bool {
  case y < 0 || x < 0 {
    // Early return on negative coordinates
    True -> False
    _ -> {
      case input |> list.drop(y) |> list.first {
        Ok(row) -> {
          //   echo row
          case row |> string.drop_start(x) |> string.first {
            Ok("#") -> True
            _ -> False
          }
        }
        _ -> False
      }
    }
  }
}

fn is_square(input: List(String), y, x, i) {
  [#(y, x), #(y + i, x), #(y, x + i), #(y + i, x + i)]
  |> list.all(fn(coords) { is_tree(input, coords.0, coords.1) })
}

/// Start top left
/// Check all distances
/// (y, x) as top left
/// (y+i, x) as bottom left
/// (y, x+i) as top right
/// (y+i, x+i) as bottom right
fn solve_part1(input: List(String)) {
  input
  |> list.index_fold(0, fn(acc1, row, y) {
    {
      row
      |> string.split("")
      |> list.index_fold(0, fn(acc2, _element, x) {
        let remaining_y = { input |> list.length } - y
        let remaining_x = { row |> string.length } - x
        let remaining = int.min(remaining_x, remaining_y)

        int.range(1, remaining, 0, fn(acc3, i) {
          case is_square(input, y, x, i) {
            True -> acc3 + 1
            _ -> acc3
          }
        })
        + acc2
      })
    }
    + acc1
  })
}

fn is_rotated_square(input: List(String), y, x, i, j) {
  [#(y, x), #(y + j, x + i), #(y + i, x - j), #(y + i + j, x + i - j)]
  |> list.all(fn(coords) { is_tree(input, coords.0, coords.1) })
}

/// Start with top left
/// (y, x) as top left
/// (y+j, x+i) as top right
/// (y+i, x-j) as bottom left
/// (y+i+j, x+i-j) as bottom right
/// i is limited to min(remaining_x, remaining_y)
/// j is limited to remaining_y
fn solve_part2(input: List(String)) {
  {
    input
    |> list.index_fold(0, fn(acc1, row, y) {
      {
        row
        |> string.split("")
        |> list.index_fold(0, fn(acc2, _element, x) {
          let remaining_y = { input |> list.length } - y
          let remaining_x = { row |> string.length } - x
          let remaining = int.min(remaining_x, remaining_y)

          int.range(1, remaining, 0, fn(acc3, i) {
            int.range(1, remaining_y, 0, fn(acc4, j) {
              case is_rotated_square(input, y, x, i, j) {
                True -> acc4 + 1
                _ -> acc4
              }
            })
            + acc3
          })
          + acc2
        })
      }
      + acc1
    })
  }
  + solve_part1(input)
}

fn to_tree(input: String) -> List(String) {
  input
  |> string.split("\n")
  |> list.map(fn(a) { a |> string.trim })
}

pub fn main() {
  let filename = "src/day03/day03_input.txt"
  // Read file
  let assert Ok(stream) = file_stream.open_read(filename)
  let forrest = stream |> read_all_lines([]) |> string.join("\n") |> to_tree

  let forrest_5_squares =
    "#.#.#
    .....
    #.#.#
    .....
    #.#.#"
    |> to_tree
  assert solve_part1(forrest_5_squares) == 5

  let forrest_30_squares =
    "#####
    #####
    #####
    #####
    #####"
    |> to_tree
  assert solve_part1(forrest_30_squares) == 30

  // Solution part 1
  echo solve_part1(forrest)

  let forrest_part2_1_square =
    "..#..
    .....
    #...#
    .....
    ..#.."
    |> to_tree
  assert solve_part2(forrest_part2_1_square) == 1

  let forrest_part2_6_squares =
    "#..#..#
    .......
    .......
    #..#..#
    .......
    .......
    #..#..#"
    |> to_tree
  assert solve_part2(forrest_part2_6_squares) == 6

  let forrest_part2_6_squares2 =
    "..#....
    ....#..
    .#....#
    ...#...
    #....#.
    ..#....
    ....#.."
    |> to_tree
  assert solve_part2(forrest_part2_6_squares2) == 6

  // Solution part 2
  echo solve_part2(forrest)
}
