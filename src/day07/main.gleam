// Run with
// gleam run -m day07/main
import gleam/dict.{type Dict}
import gleam/int
import gleam/list
import gleam/result
import gleam/string
import simplifile

pub type InputLine {
  Absolute(var: String, x: Int, y: Int)
  Relative(var: String, from: String, dx: Int, dy: Int)
  Between(var: String, first: String, second: String)
}

fn parse_coordinate(input: String) -> #(Int, Int) {
  case input |> string.split(",") {
    [a, b] -> {
      case a |> int.parse, b |> int.parse {
        Ok(c), Ok(d) -> #(c, d)
        _, _ -> panic
      }
    }
    _ -> panic
  }
}

fn parse_input(input: List(String)) -> List(InputLine) {
  input
  |> list.map(fn(row) {
    let row_split = row |> string.split(" is ")
    case row_split {
      [a, b] -> {
        case b {
          "at " <> coord -> {
            let parsed = parse_coordinate(coord)
            Absolute(a, parsed.0, parsed.1)
          }
          "between " <> rest -> {
            case rest |> string.split(" and ") {
              [first, second] -> Between(a, first, second)
              _ -> panic
            }
          }
          rest -> {
            case rest |> string.split(" from ") {
              [coord, d] -> {
                let parsed = parse_coordinate(coord)
                Relative(a, d, parsed.0, parsed.1)
              }
              _ -> panic
            }
          }
        }
      }
      _ -> panic
    }
  })
}

fn recurse(input_dict: Dict(String, InputLine), key: String) -> #(Int, Int) {
  case input_dict |> dict.get(key) {
    Ok(Absolute(_, x, y)) -> #(x, y)
    Ok(Relative(_, relative, x, y)) -> {
      let coord = recurse(input_dict, relative)
      #(coord.0 + x, coord.1 + y)
    }
    Ok(Between(_, first, second)) -> {
      let coord1 = recurse(input_dict, first)
      let coord2 = recurse(input_dict, second)
      #({ coord1.0 + coord2.0 } / 2, { coord1.1 + coord2.1 } / 2)
    }
    _ -> panic as { key <> " does not exist" }
  }
}

fn solve_part1(input: List(String)) -> String {
  let parsed_input = parse_input(input)
  let parsed_input_dict =
    parsed_input
    |> list.map(fn(a) { #(a.var, a) })
    |> dict.from_list
  let coordinate = recurse(parsed_input_dict, "SHOVEL")
  coordinate.0 |> int.to_string <> "," <> coordinate.1 |> int.to_string
}

fn solve_part2(input: List(String)) -> String {
  let parsed_input = parse_input(input)
  let parsed_input_dict =
    parsed_input
    |> list.map(fn(a) { #(a.var, a) })
    |> dict.from_list
  // Equivalent to X for my input
  let coordinate = recurse(parsed_input_dict, "CFBNGG")
  coordinate.0 |> int.to_string <> "," <> coordinate.1 |> int.to_string
}

pub fn main() {
  let filename = "src/day07/day07_input.txt"
  // Read file
  let input =
    simplifile.read(filename) |> result.unwrap("") |> string.split("\n")

  let example1 =
    "A is at 10606,13707
    B is +17,-161 from A
    C is -91,+60 from D
    E is at 10379,13888
    G is +0,-0 from H
    SHOVEL is between F and C
    F is at 9960,13817
    D is between E and B"
    |> string.split("\n")
    |> list.map(string.trim)

  let parsed = parse_input(example1)
  echo parsed
  echo solve_part1(example1)

  let solution_part1 = solve_part1(input)
  echo solution_part1

  // TODO
  let solution_part2 = solve_part2(input)
  echo solution_part2
}
