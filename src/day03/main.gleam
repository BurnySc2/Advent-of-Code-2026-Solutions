// Run with
// gleam run -m day03/main
import file_streams/file_stream
import file_streams/file_stream_error
import gleam/int
import gleam/list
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

fn is_square(input: List(String), y: Int, x: Int, i: Int) -> Bool {
  //   [#(y, x), #(y + i, x), #(y, x + i), #(y + i, x + i)]
  [#(y + i, x), #(y, x + i), #(y + i, x + i)]
  |> list.all(fn(coords) { is_tree(input, coords.0, coords.1) })
}

fn loop_over_trees(input: List(String), input_function: fn(Int, Int) -> Int) {
  input
  |> list.index_fold(0, fn(acc1, row, y) {
    {
      row
      |> string.split("")
      |> list.index_fold(0, fn(acc2, element, x) {
        case element {
          "#" -> input_function(y, x) + acc2
          _ -> acc2
        }
      })
    }
    + acc1
  })
}

/// Start top left
/// Check all distances
/// (y, x) as top left
/// (y+i, x) as bottom left
/// (y, x+i) as top right
/// (y+i, x+i) as bottom right
fn solve_part1(input: List(String)) -> Int {
  let height = input |> list.length
  let width = input |> list.first |> result.unwrap("") |> string.length
  {
    input
    |> loop_over_trees(fn(y, x) {
      let remaining = int.min(width - x, height - y)
      int.range(1, remaining, 0, fn(acc, i) {
        case is_square(input, y, x, i) {
          True -> acc + 1
          _ -> acc
        }
      })
    })
  }
}

fn is_rotated_square(
  input: List(String),
  y: Int,
  x: Int,
  i: Int,
  j: Int,
) -> Bool {
  //   [#(y, x), #(y + j, x + i), #(y + i, x - j), #(y + i + j, x + i - j)]
  [#(y + j, x + i), #(y + i, x - j), #(y + i + j, x + i - j)]
  |> list.all(fn(coords) { is_tree(input, coords.0, coords.1) })
}

/// Start with top left
/// (y, x) as top left
/// (y+j, x+i) as top right
/// (y+i, x-j) as bottom left
/// (y+i+j, x+i-j) as bottom right
/// i is limited to min(remaining_x, remaining_y)
/// j is limited to remaining_y
fn solve_part2(input: List(String)) -> Int {
  let height = input |> list.length
  let width = input |> list.first |> result.unwrap("") |> string.length
  {
    input
    |> loop_over_trees(fn(y, x) {
      let remaining_y = height - y
      let remaining_x = width - x
      let remaining = int.min(remaining_x, remaining_y)

      int.range(1, remaining, 0, fn(acc1, i) {
        int.range(1, remaining_y, 0, fn(acc2, j) {
          case is_rotated_square(input, y, x, i, j) {
            True -> acc2 + 1
            _ -> acc2
          }
        })
        + acc1
      })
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
