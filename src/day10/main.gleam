// Run with
// gleam run -m day10/main
import gleam/deque.{type Deque}
import gleam/dict
import gleam/io
import gleam/list
import gleam/result
import gleam/set.{type Set}
import gleam/string
import simplifile

import iv.{type Array}

pub type Position =
  #(Int, Int, String)

fn input_to_grid(input: List(String)) -> Array(Array(String)) {
  iv.from_list(
    input |> list.map(fn(a) { a |> string.split("") |> iv.from_list }),
  )
}

/// Return north, east, south, west neighbor as tuple
fn get_neighbors(grid: Array(Array(String)), x: Int, y: Int) -> List(Position) {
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
  [
    #(x, y - 1, north),
    #(x + 1, y, east),
    #(x, y + 1, south),
    #(x - 1, y, west),
  ]
}

// fn update_grid(
//   grid: Array(Array(String)),
//   y: Int,
//   x: Int,
//   char: String,
// ) -> Array(Array(String)) {
//   case
//     grid
//     |> iv.update(y, fn(row) {
//       case row |> iv.update(x, fn(_) { char }) {
//         Ok(new_row) -> new_row
//         _ -> panic
//       }
//     })
//   {
//     Ok(new_grid) -> new_grid
//     _ -> panic
//   }
// }

fn print_grid(grid: Array(Array(String))) {
  let grid_joined =
    grid
    |> iv.to_list
    |> list.map(fn(a) { a |> iv.to_list |> string.join("") })
    |> string.join("\n")
  io.print(grid_joined <> "\n\n")
}

fn recurse(
  grid: Array(Array(String)),
  queue: Deque(#(Int, Int, Int)),
  seen: Set(#(Int, Int)),
) -> Int {
  case queue |> deque.pop_front {
    Ok(#(#(x, y, dist_to_start), new_queue)) -> {
      let new_seen = seen |> set.insert(#(x, y))
      let #(new_queue, found) =
        get_neighbors(grid, x, y)
        |> list.fold(#(new_queue, False), fn(acc, item) {
          case seen |> set.contains(#(item.0, item.1)) {
            True -> acc
            False ->
              case item.2 {
                "S" -> #(acc.0, True)
                "#" -> acc
                "." -> #(
                  acc.0
                    |> deque.push_back(#(item.0, item.1, dist_to_start + 1)),
                  acc.1,
                )

                _ -> acc
              }
          }
        })
      case found {
        True -> {
          dist_to_start + 1
        }
        False -> recurse(grid, new_queue, new_seen)
      }
    }
    _ -> panic as "no path found"
  }
}

fn find_solution_for_robot(
  grid: Array(Array(String)),
  robot: #(Int, Int),
) -> Int {
  let queue = deque.from_list([#(robot.0, robot.1, 0)])
  recurse(grid, queue, set.new())
}

fn solve_region(grid: Array(Array(String))) -> Int {
  let robots =
    grid
    |> iv.index_fold([], fn(acc1, row, y) {
      row
      |> iv.index_fold(acc1, fn(acc2, char, x) {
        case char {
          "@" -> [#(x, y), ..acc2]
          _ -> acc2
        }
      })
    })
  robots
  |> list.fold(0, fn(acc, robot) { acc + find_solution_for_robot(grid, robot) })
}

fn solve_part1(regions: List(Array(Array(String)))) -> Int {
  regions
  |> list.fold(1, fn(acc, region) { acc * solve_region(region) })
}

pub fn main() {
  let example_filename = "src/day10/day10_example.txt"
  let example_data =
    simplifile.read(example_filename)
    |> result.unwrap("")
  let example_regions =
    example_data
    |> string.split("\n\n")
    |> list.map(fn(a) { a |> string.split("\n") |> input_to_grid })

  let solution_example = solve_part1(example_regions)
  echo solution_example
  assert solution_example == 48_384

  let filename = "src/day10/day10_input.txt"
  let input_data =
    simplifile.read(filename)
    |> result.unwrap("")
  let input_regions =
    input_data
    |> string.split("\n\n")
    |> list.map(fn(a) { a |> string.split("\n") |> input_to_grid })

  let solution_part1 = solve_part1(input_regions)
  echo solution_part1
  assert solution_part1 == 48_384
}
