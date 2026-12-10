// Run with
// gleam run -m day08/main
import gleam/float
import gleam/int
import gleam/list
import gleam/result
import gleam/string
import simplifile

pub type MyInput {
  MyInput(seed: String, pw_start: Int, pw_length: Int)
}

fn parse_input(input: List(String)) -> MyInput {
  case
    input
    |> list.map(fn(a) {
      case a {
        "Seed: " <> seed -> seed
        "Password start: " <> pw_start -> pw_start
        "Password length: " <> pw_length -> pw_length
        _ -> panic
      }
    })
  {
    [seed, start, length] ->
      MyInput(
        seed,
        start |> int.parse |> result.unwrap(-1),
        length |> int.parse |> result.unwrap(-1),
      )
    _ -> panic
  }
}

fn recurse(seed: String, step: Int, stop_length: Int) -> #(String, Int) {
  case stop_length < { seed |> string.length } + step {
    True -> #(seed, step - 1)
    False -> {
      // Slice 
      let slice = seed |> string.slice(0, step) |> string.reverse
      // Concat string
      let new_string = seed <> slice
      // echo #(new_string, seed, slice)
      recurse(new_string |> string.drop_start(1), step + 1, stop_length)
    }
  }
}

fn solve_part1(input: List(String)) -> String {
  let parsed = parse_input(input)
  let #(seed_with_min_length, cut_off) =
    recurse(parsed.seed, 1, parsed.pw_start + parsed.pw_length)
  seed_with_min_length
  |> string.slice(parsed.pw_start - 1 - cut_off, parsed.pw_length)
}

/// Gets the mapped value of a target index
fn recurse_get_mapped_index(index: Int, seed_length: Int) -> Int {
  let n =
    {
      {
        int.square_root(8 * index + 1)
        |> result.unwrap(-1.0)
        |> float.truncate
      }
      - 1
    }
    / 2
  let triangle = n * { n + 1 } / 2
  let new_index = 2 * n - { index - triangle }
  // echo #(index, n, triangle, new_index)
  case new_index < seed_length {
    True -> new_index
    False -> {
      recurse_get_mapped_index(new_index - seed_length, seed_length)
    }
  }
}

fn get_index(big_index: Int, seed: String) -> Int {
  let seed_length = seed |> string.length
  case big_index < seed_length {
    True -> big_index
    False -> recurse_get_mapped_index(big_index - seed_length, seed_length)
  }
}

fn assertions() {
  assert get_index(0, "abcde") == 0
  assert get_index(1, "abcde") == 1
  assert get_index(2, "abcde") == 2
  assert get_index(3, "abcde") == 3
  assert get_index(4, "abcde") == 4
  assert get_index(5, "abcde") == 0
  assert get_index(6, "abcde") == 2
  assert get_index(7, "abcde") == 1
  assert get_index(8, "abcde") == 4
  assert get_index(7, "abcdefgh") == 7
  assert get_index(8, "abcdefgh") == 0
  assert get_index(9, "abcdefgh") == 2
  assert get_index(10, "abcdefgh") == 1
  assert get_index(11, "abcdefgh") == 4
  assert get_index(12, "abcdefgh") == 3
  assert get_index(13, "abcdefgh") == 2
  assert get_index(14, "abcdefgh") == 6
  assert get_index(15, "abcdefgh") == 5
  assert get_index(16, "abcdefgh") == 4
  assert get_index(17, "abcdefgh") == 3
  // 18 to 8 to 0
  assert get_index(18, "abcdefgh") == 0
  assert get_index(19, "abcdefgh") == 7
  assert get_index(20, "abcdefgh") == 6
  assert get_index(21, "abcdefgh") == 5
  assert get_index(22, "abcdefgh") == 4
  assert get_index(23, "abcdefgh") == 1
  assert get_index(24, "abcdefgh") == 2
  assert get_index(25, "abcdefgh") == 0
  assert get_index(26, "abcdefgh") == 7
  // 33 to 14 to 6
  assert get_index(33, "abcdefgh") == 0
  assert get_index(36, "abcdefgh") == 6
  assert get_index(41, "abcdefgh") == 2
}

fn solve_part2(input: List(String), addition: Int) -> String {
  let parsed_temp = parse_input(input)
  let parsed = MyInput(..parsed_temp, pw_start: parsed_temp.pw_start + addition)

  let indices =
    int.range(
      parsed.pw_start - 1,
      parsed.pw_start + parsed.pw_length - 1,
      [],
      fn(acc, i) { [i, ..acc] },
    )
    |> list.reverse
    |> list.map(fn(a) {
      a |> get_index(parsed.seed) |> string.slice(parsed.seed, _, 1)
    })
  indices |> string.join("")
}

pub fn main() {
  let filename = "src/day08/day08_input.txt"
  // Read file
  let input =
    simplifile.read(filename) |> result.unwrap("") |> string.split("\n")

  let example1 =
    "Seed: abcde
    Password start: 60
    Password length: 8"
    |> string.split("\n")
    |> list.map(string.trim)

  let example1_solution = solve_part1(example1)
  echo example1_solution
  assert example1_solution == "dceacbed"

  assertions()

  let solution_part1 = solve_part1(input)
  echo solution_part1
  let solution_part1_with_part2_method = solve_part2(input, 0)
  echo solution_part1_with_part2_method
  assert solution_part1 == solution_part1_with_part2_method

  let solution_part2 = solve_part2(input, 100_000_000_000_000)
  echo solution_part2
}
