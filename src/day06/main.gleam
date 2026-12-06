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

fn get_lights_with_n_connections(connections: Grid, n: Int) -> List(Light) {
  connections
  |> dict.to_list
  |> list.filter(fn(conn) {
    {
      conn.1
      |> list.filter(fn(a) { connections |> dict.has_key(a) })
      |> list.length
    }
    == n
  })
  |> list.map(fn(conn) { conn.0 })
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
  // echo new_connections
  case new_connections |> dict.size == 1 {
    True -> new_connections
    False -> recurse_remove_outer_layers(new_connections)
  }
}

fn solve_part1(input: List(String)) -> Int {
  let connections = get_connections_from_file(input)
  // echo connections
  let last_grid = recurse_remove_outer_layers(connections)
  // echo last_grid
  let center_lights = last_grid |> dict.keys
  case center_lights {
    [c] -> c |> int.parse |> result.unwrap(-1)
    [] -> panic as "List contains no lights"
    _ -> panic as "List contains too many lights"
  }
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
  echo solution_example1

  let solution_part1 = solve_part1(input)
  echo solution_part1
}
