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

fn get_position(grid: Array(Array(String)), x: Int, y: Int) -> String {
  case grid |> iv.get(y) {
    Ok(row) -> row |> iv.get_or_default(x, "")
    _ -> ""
  }
}

fn recurse(
  grid: Array(Array(String)),
  queue: Deque(#(List(#(Int, Int)), Int)),
  seen: Set(List(#(Int, Int))),
) -> Int {
  case queue |> deque.pop_front {
    Ok(#(#(positions, dist_to_start), new_queue)) -> {
      let _temp = case { seen |> set.size } % 10_000 == 0 {
        True -> {
          echo #(queue |> deque.length, seen |> set.size, dist_to_start)
          1
        }
        _ -> 1
      }
      //, dist_to_start, positions)
      // Update queue with offsets applied to all robots' positions
      let #(new_queue, new_seen, found) =
        [#(0, -1), #(1, 0), #(0, 1), #(-1, 0)]
        |> list.fold(#(new_queue, seen, False), fn(acc, offset) {
          // Update all robot positions
          let new_positions =
            positions
            |> list.map(fn(pos) {
              let new_pos = #(pos.0 + offset.0, pos.1 + offset.1)
              case get_position(grid, new_pos.0, new_pos.1) {
                "." | "@" | "S" -> new_pos
                _ -> pos
              }
            })
          // If no robot moved, skip
          // If new position already known, skip
          case
            positions == new_positions || acc.1 |> set.contains(new_positions)
          {
            True -> acc
            False -> #(
              acc.0
                |> deque.push_back(#(new_positions, dist_to_start + 1)),
              acc.1 |> set.insert(new_positions),
              acc.2
                || new_positions
              |> list.all(fn(pos) { get_position(grid, pos.0, pos.1) == "S" }),
            )
          }
        })
      // Recurse with new queue and current position marked as seen
      // If all robot positions ar on "S", return
      case found {
        True -> dist_to_start + 1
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
  let queue = deque.from_list([#([#(robot.0, robot.1)], 0)])
  recurse(grid, queue, set.from_list([[robot]]))
}

fn get_robots_positions(grid: Array(Array(String))) -> List(#(Int, Int)) {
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
}

fn solve_region(grid: Array(Array(String))) -> Int {
  grid
  |> get_robots_positions
  |> list.fold(0, fn(acc, robot) { acc + find_solution_for_robot(grid, robot) })
}

fn solve_part1(regions: List(Array(Array(String)))) -> Int {
  regions
  |> list.fold(1, fn(acc, region) { acc * solve_region(region) })
}

fn find_solution_for_grouped_robots(
  grid: Array(Array(String)),
  robots: List(#(Int, Int)),
) -> Int {
  // [(x1, y1), (x2, y2), (x3, y3), ]
  let queue = deque.from_list([#(robots, 0)])
  let solution = recurse(grid, queue, set.from_list([robots]))
  echo #("Solution:", solution)
  solution
}

fn solve_region_part2(region: Array(Array(String))) -> Int {
  echo #(
    "Solving for region",
    region
      |> get_robots_positions,
  )
  region
  |> get_robots_positions
  |> find_solution_for_grouped_robots(region, _)
}

fn solve_part2(regions: List(Array(Array(String)))) -> Int {
  regions
  |> list.index_fold(1, fn(acc, region, _index) {
    acc * solve_region_part2(region)
    // case index {
    //   1 -> acc * solve_region_part2(region)
    //   _ -> acc
    // }
  })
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
  assert solution_part1 == 37_190_016_000

  let solution_example_part2 = solve_part2(example_regions)
  echo solution_example_part2
  assert solution_example_part2 == 21 * 16 * 34

  // TODO Rerun when we have 32gb of ram
  let solution_part2 = solve_part2(input_regions)
  echo solution_part2
  // assert solution_part2 == 21 * 16 * 34
}
