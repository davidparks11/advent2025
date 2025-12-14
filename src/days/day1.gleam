import gleam/int
import gleam/list
import gleam/order
import gleam/result
import gleam/string
import util/files
import util/problems

pub fn part_one(input: String) -> problems.Output {
  let dial_movements = parse_input(input)
  problems.IntOutput(count_zero_positions(50, dial_movements, 0))
}

pub fn part_two(input: String) -> problems.Output {
  let dial_movements = parse_input(input)
  problems.IntOutput(count_zero_passes(50, dial_movements, 0))
}

fn count_zero_positions(pos: Int, movements: List(Int), acc: Int) -> Int {
  case pos, movements {
    0, [first, ..rest] ->
      count_zero_positions({ pos + first } % 100, rest, acc + 1)
    _, [first, ..rest] -> count_zero_positions({ pos + first } % 100, rest, acc)
    _, [] -> acc
  }
}

fn count_zero_passes(pos: Int, movements: List(Int), acc: Int) -> Int {
  let #(zero_count, next_pos) = case movements {
    [first, ..] -> move_dial(pos, first)
    _ -> #(0, 0)
  }
  case movements {
    [_, ..rest] -> count_zero_passes(next_pos, rest, acc + zero_count)
    [] -> acc
  }
}

fn move_dial(pos: Int, movement: Int) -> #(Int, Int) {
  let unormalized_pos = pos + movement
  case int.compare(unormalized_pos, 0) {
    order.Eq -> #(1, 0)
    order.Gt -> #(unormalized_pos / 100, unormalized_pos % 100)
    order.Lt ->
      case pos {
        0 -> #(
          int.absolute_value(unormalized_pos / 100),
          int.modulo(100 + unormalized_pos, 100)
            |> result.unwrap(0),
        )
        _ -> #(
          int.absolute_value(unormalized_pos / 100) + 1,
          int.modulo(100 + unormalized_pos, 100)
            |> result.unwrap(0),
        )
      }
  }
}

fn parse_input(input: String) -> List(Int) {
  let lines = files.lines(input)
  use movements, line <- list.fold(over: lines, from: [])
  let direction = string.slice(line, 0, 1)
  let assert Ok(movement_count) =
    string.slice(line, 1, string.length(line) - 1)
    |> int.parse

  let movement_count = case direction {
    "L" -> -movement_count
    "R" -> movement_count
    _ -> panic as "String value was not L or R"
  }
  list.append(movements, [movement_count])
}
