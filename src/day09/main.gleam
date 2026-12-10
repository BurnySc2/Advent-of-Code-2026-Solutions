// Run with
// gleam run -m day09/main
import gleam/dict.{type Dict}
import gleam/int
import gleam/io
import gleam/list
import gleam/result
import gleam/string
import simplifile

import iv.{type Array}

fn input_to_grid(input: List(String)) -> Array(Array(String)) {
  iv.from_list(
    input |> list.map(fn(a) { a |> string.split("") |> iv.from_list }),
  )
}

fn get_printing_cost(grid: Array(Array(String))) -> Int {
  let cost =
    [
      #("|", 2),
      #("-", 3),
      #("F", 5),
      #("7", 7),
      #("L", 11),
      #("J", 13),
    ]
    |> dict.from_list
  let calc_cost = fn(char: String, x: Int, y: Int) -> Int {
    case cost |> dict.get(char) {
      Ok(char_cost) -> char_cost * { 1 + y + x * 1000 }
      _ -> 0
    }
  }
  grid
  |> iv.index_fold(0, fn(acc1, row, y) {
    row
    |> iv.index_fold(acc1, fn(acc2, char, x) {
      // echo #(char, y, x, calc_cost(char, x, y))
      acc2 + calc_cost(char, x, y)
    })
  })
}

/// Return north, east, south, west neighbor as tuple
fn get_neighbors(
  grid: Array(Array(String)),
  y: Int,
  x: Int,
) -> #(String, String, String, String) {
  let north = case grid |> iv.get(y - 1) {
    Ok(row) -> row |> iv.get_or_default(x, "")
    _ -> ""
  }
  let east = case grid |> iv.get(y) {
    Ok(row) -> row |> iv.get_or_default(x + 1, "")
    _ -> ""
  }
  let south = case grid |> iv.get(y + 1) {
    Ok(row) -> row |> iv.get_or_default(x, "")
    _ -> ""
  }
  let west = case grid |> iv.get(y) {
    Ok(row) -> row |> iv.get_or_default(x - 1, "")
    _ -> ""
  }
  #(north, east, south, west)
}

/// Return True for inwards-pointing and False for not
fn check_neighbors(
  neighbors: #(String, String, String, String),
) -> #(Bool, Bool, Bool, Bool) {
  #(
    ["|", "F", "7", "."] |> list.contains(neighbors.0),
    ["-", "7", "J", "."] |> list.contains(neighbors.1),
    ["|", "L", "J", "."] |> list.contains(neighbors.2),
    ["-", "F", "L", "."] |> list.contains(neighbors.3),
  )
}

fn update_grid(
  grid: Array(Array(String)),
  y: Int,
  x: Int,
  char: String,
) -> Array(Array(String)) {
  case
    grid
    |> iv.update(y, fn(row) {
      case row |> iv.update(x, fn(_) { char }) {
        Ok(new_row) -> new_row
        _ -> panic
      }
    })
  {
    Ok(new_grid) -> new_grid
    _ -> panic
  }
}

fn deduce_grid(grid: Array(Array(String))) -> Array(Array(String)) {
  let #(new_grid, grid_changed) =
    grid
    |> iv.index_fold(#(grid, False), fn(acc1, row, y) {
      row
      |> iv.index_fold(acc1, fn(acc2, char, x) {
        case char {
          "." -> {
            let neighbors = get_neighbors(acc2.0, y, x)
            case neighbors, neighbors |> check_neighbors {
              // Vertical
              #("|", _, "|", _), _
              | #("|", _, "L", _), _
              | #("|", _, "J", _), _
              | #("F", _, "|", _), _
              | #("F", _, "L", _), _
              | #("F", _, "J", _), _
              | #("7", _, "|", _), _
              | #("7", _, "L", _), _
              | #("7", _, "J", _), _
              -> #(acc2.0 |> update_grid(y, x, "|"), True)
              // Horizontal
              #(_, "-", _, "-"), _
              | #(_, "-", _, "F"), _
              | #(_, "-", _, "L"), _
              | #(_, "J", _, "-"), _
              | #(_, "J", _, "F"), _
              | #(_, "J", _, "L"), _
              | #(_, "7", _, "-"), _
              | #(_, "7", _, "F"), _
              | #(_, "7", _, "L"), _
              -> #(acc2.0 |> update_grid(y, x, "-"), True)
              // Top left
              #(_, "-", "|", _), _
              | #(_, "-", "L", _), _
              | #(_, "-", "J", _), _
              | #(_, "7", "|", _), _
              | #(_, "7", "L", _), _
              | #(_, "7", "J", _), _
              | #(_, "J", "|", _), _
              | #(_, "J", "L", _), _
              | #(_, "J", "J", _), _
              -> #(acc2.0 |> update_grid(y, x, "F"), True)
              // Top right
              #(_, _, "|", "-"), _
              | #(_, _, "|", "F"), _
              | #(_, _, "|", "L"), _
              | #(_, _, "L", "-"), _
              | #(_, _, "L", "F"), _
              | #(_, _, "L", "L"), _
              | #(_, _, "J", "-"), _
              | #(_, _, "J", "F"), _
              | #(_, _, "J", "L"), _
              -> #(acc2.0 |> update_grid(y, x, "7"), True)
              // Bottom left
              #("|", "-", _, _), _
              | #("|", "7", _, _), _
              | #("|", "J", _, _), _
              | #("F", "-", _, _), _
              | #("F", "7", _, _), _
              | #("F", "J", _, _), _
              | #("7", "-", _, _), _
              | #("7", "7", _, _), _
              | #("7", "J", _, _), _
              -> #(acc2.0 |> update_grid(y, x, "L"), True)
              // Bottom right
              #("|", _, _, "-"), _
              | #("|", _, _, "F"), _
              | #("|", _, _, "L"), _
              | #("F", _, _, "-"), _
              | #("F", _, _, "F"), _
              | #("F", _, _, "L"), _
              | #("7", _, _, "-"), _
              | #("7", _, _, "F"), _
              | #("7", _, _, "L"), _
              -> #(acc2.0 |> update_grid(y, x, "J"), True)
              // Other
              _, #(True, False, True, False) -> #(
                acc2.0 |> update_grid(y, x, "|"),
                True,
              )
              _, #(False, True, False, True) -> #(
                acc2.0 |> update_grid(y, x, "-"),
                True,
              )
              _, #(False, True, True, False) -> #(
                acc2.0 |> update_grid(y, x, "F"),
                True,
              )
              _, #(False, False, True, True) -> #(
                acc2.0 |> update_grid(y, x, "7"),
                True,
              )
              _, #(True, True, False, False) -> #(
                acc2.0 |> update_grid(y, x, "L"),
                True,
              )
              _, #(True, False, False, True) -> #(
                acc2.0 |> update_grid(y, x, "J"),
                True,
              )
              _, _ -> acc2
            }
          }
          _ -> acc2
        }
      })
    })
  // print_grid(new_grid)
  case grid_changed {
    True -> {
      // echo "new grid"
      deduce_grid(new_grid)
    }
    False -> grid
  }
}

fn print_grid(grid: Array(Array(String))) {
  let grid_joined =
    grid
    |> iv.to_list
    |> list.map(fn(a) { a |> iv.to_list |> string.join("") })
    |> string.join("\n")
  io.print(grid_joined <> "\n\n")
}

fn solve_part1(input: List(String)) -> Int {
  input |> input_to_grid |> deduce_grid() |> get_printing_cost
}

pub fn main() {
  let filename = "src/day09/day09_input.txt"
  // Read file
  let input =
    simplifile.read(filename) |> result.unwrap("") |> string.split("\n")

  let example1 =
    "F-7
    |#|
    L-J"
    |> string.split("\n")
    |> list.map(string.trim)

  let example1_grid = example1 |> input_to_grid
  echo example1_grid
  let example1_grid_cost = get_printing_cost(example1_grid)
  echo example1_grid_cost
  assert example1_grid_cost == 50_104

  let example2 =
    "...#..
    ......
    F...F.
    L..7..
    ......
    ...#.."
    |> string.split("\n")
    |> list.map(string.trim)
  let example2_grid = example2 |> input_to_grid
  // echo example2_grid
  let example2_deduced_grid = deduce_grid(example2_grid)
  let final_example2_grid =
    "F-7#F7
    L.....
    F..JF.
    L..7..
    F.....
    L-J#LJ"
    |> string.split("\n")
    |> list.map(string.trim)
    |> input_to_grid

  print_grid(example2_grid)
  echo "deduced grid"
  print_grid(example2_deduced_grid)
  echo "deduced grid how it should be"
  print_grid(final_example2_grid)

  let example3 =
    "..........
    .|.F..|...
    ..|....-..
    ...L.F-..J
    L...#...-.
    .....-...|
    ..7#L..|..
    |.........
    ..||..-.-.
    .........."
    |> string.split("\n")
    |> list.map(string.trim)
  let example3_grid = example3 |> input_to_grid
  let example3_deduced_grid = deduce_grid(example3_grid)
  let final_example3_grid =
    "F7F-.....7
    |||F..|L..
    ..||FJL-..
    ...LJF-..J
    L..7#L..-7
    F..JF-.F7|
    |F7#L..|||
    |||F...JLJ
    ||||..---7
    LJLJL----J"
    |> string.split("\n")
    |> list.map(string.trim)
    |> input_to_grid

  print_grid(example3_grid)
  echo "deduced grid"
  print_grid(example3_deduced_grid)
  echo "deduced grid how it should be"
  print_grid(final_example3_grid)

  assert iv.equal(example3_deduced_grid, final_example3_grid)
  // let parsed = parse_input(example1)
  // echo parsed
  // echo solve_part1(example1)

  let solution_part1 = solve_part1(input)
  echo solution_part1
}
