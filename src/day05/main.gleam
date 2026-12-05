// Run with
// gleam run -m day05/main
import gleam/bool
import gleam/int
import gleam/list
import gleam/result
import gleam/string
import simplifile

fn keep_below_10k(old_number: Int, new_number: Int) {
  case new_number < 10_000 {
    True -> new_number
    False -> old_number
  }
}

fn calculate_number(number: Int, operations: List(String)) -> Int {
  case operations {
    [] -> number
    [op, ..rest] -> {
      case op, int.parse(op) {
        _, Ok(n) -> {
          calculate_number(keep_below_10k(number, number * 10 + n), rest)
        }

        "oct", _ ->
          case int.to_base8(number) |> int.parse {
            Ok(n) -> calculate_number(keep_below_10k(number, n), rest)
            _ -> panic as "unparseable"
          }

        "bksp", _ -> calculate_number(number / 10, rest)

        "*" <> mul, _ ->
          case int.parse(mul) {
            Ok(n) -> calculate_number(keep_below_10k(number, number * n), rest)
            _ -> panic as "unparseable"
          }

        "/" <> div, _ ->
          case int.parse(div) {
            Ok(n) -> calculate_number(number / n, rest)
            _ -> panic as "unparseable"
          }

        replace, _ ->
          case replace |> string.split("->") {
            [a, b] ->
              calculate_number(
                case
                  number |> int.to_string |> string.replace(a, b) |> int.parse
                {
                  Ok(n) -> n
                  _ -> panic as "unparseable"
                },
                rest,
              )
            _ -> panic as "unparseable"
          }

        _, _ -> panic as "unparseable"
      }
    }
    _ -> panic as "unparseable"
  }
}

fn remove_no_ops(operations: List(String)) -> List(String) {
  case operations {
    [] -> []
    [op, ..rest] ->
      case op, int.parse(op) {
        _, Ok(_) -> operations
        "bksp", _ | "oct", _ | "/" <> _, _ | "*" <> _, _ -> rest
        replace, _ -> {
          case replace |> string.split("->") {
            [a, _] if a != "0" -> rest
            _ -> operations
          }
        }
      }
  }
}

fn itertools_product(
  my_list: List(List(String)),
  to_choose_from: List(String),
  repeat: Int,
) -> List(List(String)) {
  // my_list may be empty
  let #(repeat, my_list) = case my_list {
    [] -> #(repeat - 1, to_choose_from |> list.map(fn(a) { [a] }))
    _ -> #(repeat, my_list)
  }

  // Simplify list of first operation is no-op
  let my_list =
    my_list
    |> list.map(remove_no_ops)
    |> list.filter(fn(a) { a |> list.is_empty |> bool.negate })

  case repeat {
    0 -> my_list
    _ -> {
      itertools_product(
        {
          to_choose_from
          |> list.map(fn(a) {
            my_list
            |> list.map(fn(b) { list.append(b, [a]) })
          })
          |> list.flatten
        },
        to_choose_from,
        repeat - 1,
      )
    }
  }
}

pub fn main() {
  let filename = "src/day05/day05_input.txt"
  // Read file
  let input = simplifile.read(filename) |> result.unwrap("")
  let options =
    input
    |> string.split(" ")
    |> list.map(fn(a) {
      a |> string.replace("[", "") |> string.replace("]", "") |> string.trim
    })

  echo itertools_product([], ["a", "b", "c"], 3)

  let solution_part1 =
    itertools_product([], options, 3)
    |> list.map(fn(operations) { calculate_number(0, operations) })
    |> list.unique
    |> int.sum
  // 15355
  echo solution_part1
  // let solution_part2 =
  //   itertools_product([], options, 9)
  //   |> list.map(fn(operations) { calculate_number(0, operations) })
  //   |> list.unique
  //   |> int.sum
  // // 15355
  // echo solution_part2
}
