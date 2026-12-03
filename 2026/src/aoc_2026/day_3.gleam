import gleam/dict
import gleam/list
import gleam/result
import gleam/string

pub fn solve(input: String, part: Int) {
  let grid =
    input
    |> string.split("\n")
    |> list.map(string.to_graphemes)

  let max_x = list.length(grid)
  let max_y =
    list.length(
      grid
      |> list.first
      |> result.unwrap([]),
    )

  let grid_dict =
    grid
    |> list.index_map(fn(line, y) {
      list.index_map(line, fn(point, x) { #(#(x, y), point == "#") })
    })
    |> list.flatten
    |> dict.from_list

  dict.fold(grid_dict, 0, fn(acc, key, value) {
    case value {
      True ->
        acc + find_squares(grid_dict, key.0, key.1, max_x, max_y, 1, 0, part)
      _ -> acc
    }
  })
}

pub fn find_squares(
  grid_dict: dict.Dict(#(Int, Int), Bool),
  x: Int,
  y: Int,
  max_x: Int,
  max_y: Int,
  n_1: Int,
  n_2: Int,
  part: Int,
) {
  case x + n_1 < max_x && y + n_1 + n_2 < max_y && x - n_2 >= 0, part {
    // part 1 so increment n_1 only. If we're in the inner loop of part 2 that's chill too.
    True, 1 -> {
      case
        get_point(grid_dict, x + n_1, y + n_2)
        && get_point(grid_dict, x + n_1 - n_2, y + n_2 + n_1)
        && get_point(grid_dict, x - n_2, y + n_1)
      {
        True -> 1
        _ -> 0
      }
      + find_squares(grid_dict, x, y, max_x, max_y, n_1 + 1, n_2, 1)
    }
    // part 2 so increment n_2
    True, _ ->
      find_squares(grid_dict, x, y, max_x, max_y, 1, n_2, 1)
      + find_squares(grid_dict, x, y, max_x, max_y, 1, n_2 + 1, part)
    _, _ -> 0
  }
}

pub fn get_point(grid_dict: dict.Dict(#(Int, Int), Bool), x: Int, y: Int) {
  result.unwrap(dict.get(grid_dict, #(x, y)), False)
}

pub fn pt_1(input: String) {
  solve(input, 1)
}

pub fn pt_2(input: String) {
  solve(input, 2)
}
