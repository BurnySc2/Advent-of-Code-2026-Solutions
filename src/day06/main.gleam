// Run with
// gleam run -m day06/main
import gleam/dict.{type Dict}
import gleam/int
import gleam/list
import gleam/option.{Some}
import gleam/result
import gleam/string
import simplifile

type Light =
  String

type Grid =
  Dict(Light, List(Light))

fn insert_light_data(
  conncections: Grid,
  light: Light,
  others: List(Light),
) -> Grid {
  others
  |> list.fold(conncections, fn(acc, key) {
    acc
    |> dict.upsert(key, fn(entry) {
      case entry {
        Some(values) -> [light, ..values]
        _ -> [light]
      }
    })
  })
  |> dict.upsert(light, fn(entry) {
    case entry {
      Some(values) -> list.append(values, others)
      _ -> others
    }
  })
}

/// Parse file and generate dict of connections
fn get_connections_from_file(input_data: List(String)) -> Grid {
  input_data
  |> list.fold(dict.new(), fn(acc, line) {
    case line |> string.split("-") {
      [a, b] -> {
        let items = b |> string.split(",")
        acc |> insert_light_data(a, items)
      }
      _ -> panic as "unknown"
    }
  })
}

fn light_get_values(connections: Grid, light: Light) -> List(Light) {
  case connections |> dict.get(light) {
    Ok(values) -> values
    _ -> []
  }
}

fn light_get_values_count(connections: Grid, light: Light) -> Int {
  connections |> light_get_values(light) |> list.length
}

fn light_get_active_values(connections: Grid, light: Light) -> List(Light) {
  connections
  |> light_get_values(light)
  |> list.filter(fn(a) { connections |> dict.has_key(a) })
}

fn light_get_active_neighbors_count(connections: Grid, light: Light) -> Int {
  connections |> light_get_active_values(light) |> list.length
}

fn get_lights_with_n_connections(connections: Grid, n: Int) -> List(Light) {
  connections
  |> dict.keys
  |> list.filter(fn(light) {
    light_get_active_neighbors_count(connections, light) == n
  })
}

/// Get the four corners of a grid
fn get_corners_of_grid(connections: Grid) -> List(Light) {
  connections |> get_lights_with_n_connections(2)
}

fn get_edges_of_grid(connections: Grid) -> List(Light) {
  connections |> get_lights_with_n_connections(3)
}

fn remove_outer_layer(connections: Grid) -> Grid {
  list.flatten([
    get_corners_of_grid(connections),
    get_edges_of_grid(connections),
  ])
  |> dict.drop(connections, _)
}

fn recurse_remove_outer_layers(connection: Grid) -> Grid {
  let new_connections = remove_outer_layer(connection)
  case new_connections |> dict.size == 1 {
    True -> new_connections
    False -> recurse_remove_outer_layers(new_connections)
  }
}

fn solve_part1(input: List(String)) -> Int {
  let connections = get_connections_from_file(input)
  let last_grid = recurse_remove_outer_layers(connections)
  let center_lights = last_grid |> dict.keys
  case center_lights {
    [c] -> c |> int.parse |> result.unwrap(-1)
    [] -> panic as "List contains no lights"
    _ -> panic as "List contains too many lights"
  }
}

/// Recurse row
fn recurse_follow(
  grid: Grid,
  current_list: List(String),
  came_from: Light,
  current: Light,
) -> List(String) {
  let #(new_current, end_reached) = case
    grid |> light_get_active_values(current)
  {
    values -> {
      let values = values |> list.filter(fn(a) { a != came_from })
      case values {
        [a, b] -> {
          let count_a = light_get_active_neighbors_count(grid, a)
          let count_a_all = light_get_values_count(grid, a)
          let count_b = light_get_active_neighbors_count(grid, b)
          let count_b_all = light_get_values_count(grid, b)
          // echo #(
          //   came_from,
          //   current,
          //   values,
          //   grid |> light_get_active_values(current),
          //   grid |> light_get_active_values(a),
          //   grid |> light_get_active_values(b),
          //   grid |> dict.get(a),
          //   grid |> dict.get(b),
          // )
          // A--B--C--D
          // |  |  |  |
          // E--F--G--H
          // |  |  |  |
          // I--J--K--L
          // |  |  |  |
          // M--N--O--P
          case count_a, count_b, count_a_all, count_b_all {
            // Case #(came_from: C, current: B), end of first row
            2, 4, _, _ -> #(a, True)
            4, 2, _, _ -> #(b, True)
            // Case #(came_from: I, current: J), end of other row (not first or last)
            2, 3, _, _ -> #(a, True)
            3, 2, _, _ -> #(b, True)
            // Case #(came_from: D, current: C), row in progress
            3, 4, _, _ -> #(a, False)
            4, 3, _, _ -> #(b, False)
            // Special case last row #(came_from: L, current: K), J has 3 and O has 3 active neighbors
            3, 3, 4, 3 -> #(a, False)
            3, 3, 3, 4 -> #(b, False)
            a, b, c, d -> {
              echo #(a, b, c, d)
              panic
            }
          }
        }
        // Final corner of the grid
        [a] -> #(a, False)
        [] -> #(current, True)
        temp -> {
          echo #(came_from, current, temp)
          panic
        }
      }
    }
  }

  case end_reached {
    True ->
      case current_list |> list.contains(new_current) {
        False -> current_list |> list.append([new_current])
        True -> current_list
      }
    _ ->
      recurse_follow(
        grid,
        current_list |> list.append([new_current]),
        current,
        new_current,
      )
  }
}

fn recurse_convert_grapth_to_2d(
  grid: Grid,
  grid_2d: List(List(String)),
) -> List(List(String)) {
  let #(first, second) = case grid_2d {
    // Pick initial ids
    [] -> {
      let corners = get_corners_of_grid(grid)
      let assert Ok(first) = corners |> list.first()
      let assert Ok(second) = case grid |> dict.get(first) {
        Ok(values) -> values |> list.first
        _ -> panic
      }
      #(first, second)
    }
    // This gets executed from second row
    [[x1, x2, ..], ..] -> {
      let y1 =
        grid
        |> dict.keys
        |> list.fold("", fn(acc, a) {
          case acc != "" {
            True -> acc
            False -> {
              case grid |> dict.get(a) {
                Ok(values) -> {
                  case values |> list.contains(x1) {
                    True -> a
                    _ -> acc
                  }
                }
                _ -> panic
              }
            }
          }
        })
      let y2 =
        grid
        |> dict.keys
        |> list.fold("", fn(acc, a) {
          case acc != "" {
            True -> acc
            False -> {
              case grid |> dict.get(a) {
                Ok(values) -> {
                  case
                    values |> list.contains(x2),
                    values |> list.contains(y1)
                  {
                    True, True -> a
                    _, _ -> acc
                  }
                }
                _ -> panic
              }
            }
          }
        })
      #(y1, y2)
    }
    _ -> panic
  }

  let collected_row = recurse_follow(grid, [first, second], first, second)
  let new_grid = grid |> dict.drop(collected_row)
  case new_grid |> dict.is_empty {
    True -> [collected_row, ..grid_2d] |> list.map(list.reverse) |> list.reverse
    False -> recurse_convert_grapth_to_2d(new_grid, [collected_row, ..grid_2d])
  }
}

fn get_coords_of_light(
  grid_2d: List(List(String)),
  needle: Light,
) -> #(Int, Int) {
  grid_2d
  |> list.index_fold(#(-1, -1), fn(acc1, row, y) {
    row
    |> list.index_fold(acc1, fn(acc2, light_id, x) {
      case acc2 {
        #(-1, -1) -> {
          case needle == light_id {
            True -> #(y, x)
            False -> acc2
          }
        }
        _ -> acc2
      }
    })
  })
}

fn solve_part2(input: List(String)) -> String {
  let connections = get_connections_from_file(input)
  let graph_2d = recurse_convert_grapth_to_2d(connections, [])
  // echo get_coords_of_light(graph_2d, "1")
  // echo get_coords_of_light(graph_2d, "2")
  // echo get_coords_of_light(graph_2d, "3")
  // echo get_coords_of_light(graph_2d, "2026")

  let coord_id_1 = get_coords_of_light(graph_2d, "1")
  let target_coord_id_1 = #(47, 30)
  let offset = #(
    target_coord_id_1.0 - coord_id_1.0,
    target_coord_id_1.1 - coord_id_1.1,
  )

  let coord_id_2026 = get_coords_of_light(graph_2d, "2026")
  let target_coord_id_2026 = #(
    coord_id_2026.0 + offset.0,
    coord_id_2026.1 + offset.1,
  )

  target_coord_id_2026.0 |> int.to_string
  <> ","
  <> target_coord_id_2026.1 |> int.to_string
}

pub fn main() {
  let filename = "src/day06/day06_input.txt"
  // Read file
  let input =
    simplifile.read(filename) |> result.unwrap("") |> string.split("\n")

  let example1 =
    "7-8
    6-9,8
    1-4,6
    5-7,6,2
    9-2,4
    3-1
    8-3"
    |> string.split("\n")
    |> list.map(string.trim)

  let solution_example1 = solve_part1(example1)
  assert solution_example1 == 6

  let solution_part1 = solve_part1(input)
  echo solution_part1

  echo solve_part2(input)
}
