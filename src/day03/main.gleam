// Run with
// gleam run -m day03/main
import gleam/list
import gleam/result
import gleam/set.{type Set}
import gleam/string
import simplifile

/// (A, B, ...) -> [(A, A), (A, B), (B, B), (B, A), ...]
fn cartesian_product(items) {
  items
  |> list.map(fn(a) {
    items
    |> list.map(fn(b) { #(a, b) })
  })
  |> list.flatten
}

fn find_trees(input: List(String)) -> Set(#(Int, Int)) {
  input
  |> list.index_fold([], fn(acc1, row, y) {
    row
    |> string.split("")
    |> list.index_fold(acc1, fn(acc2, char, x) {
      case char {
        "#" -> [#(y, x), ..acc2]
        _ -> acc2
      }
    })
  })
  |> set.from_list
}

fn is_tree(trees: Set(#(Int, Int)), y: Int, x: Int) -> Bool {
  case x < 0 || y < 0 {
    True -> False
    _ -> trees |> set.contains(#(y, x))
  }
}

fn is_square(trees: Set(#(Int, Int)), y: Int, x: Int, i: Int) -> Bool {
  //   [#(y, x), #(y + i, x), #(y, x + i), #(y + i, x + i)]
  [#(y + i, x), #(y, x + i), #(y + i, x + i)]
  |> list.all(fn(coords) { is_tree(trees, coords.0, coords.1) })
}

/// Start top left
/// Check all distances
/// (y, x) as top left
/// (y+i, x) as bottom left
/// (y, x+i) as top right
/// (y+i, x+i) as bottom right
fn solve_part1(input: List(String)) -> Int {
  let trees = input |> find_trees

  trees
  |> set.to_list
  |> cartesian_product
  |> list.fold(0, fn(acc, two_trees) {
    let #(#(y1, x1), #(y2, x2)) = two_trees
    case y2 - y1, x2 - x1 {
      j, i if j == 0 && 0 < i -> {
        case is_square(trees, y1, x1, i) {
          True -> 1
          _ -> 0
        }
      }
      _, _ -> 0
    }
    + acc
  })
}

fn is_rotated_square(
  trees: Set(#(Int, Int)),
  y: Int,
  x: Int,
  i: Int,
  j: Int,
) -> Bool {
  // [#(y, x), #(y + j, x + i), #(y + i, x - j), #(y + i + j, x + i - j)]
  [#(y + i, x - j), #(y + i + j, x + i - j)]
  |> list.all(fn(coords) { is_tree(trees, coords.0, coords.1) })
}

/// Start with top left
/// (y, x) as top left
/// (y+j, x+i) as top right
/// (y+i, x-j) as bottom left
/// (y+i+j, x+i-j) as bottom right
/// i is limited to min(remaining_x, remaining_y)
/// j is limited to remaining_y
fn solve_part2(input: List(String)) -> Int {
  let trees = input |> find_trees

  {
    trees
    |> set.to_list
    |> cartesian_product
    |> list.fold(0, fn(acc, two_trees) {
      let #(#(y1, x1), #(y2, x2)) = two_trees
      case y2 - y1, x2 - x1 {
        j, i if 0 < i && 0 < j -> {
          case is_rotated_square(trees, y1, x1, i, j) {
            True -> 1
            _ -> 0
          }
        }
        _, _ -> 0
      }
      + acc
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
  let forrest = simplifile.read(filename) |> result.unwrap("") |> to_tree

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
