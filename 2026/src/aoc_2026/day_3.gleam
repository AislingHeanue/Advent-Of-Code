import gleam/dict
import gleam/list
import gleam/result
import gleam/string

pub fn solve(input: String, part: Int) {
  let grid =
    input
    |> string.split("\n")
    |> list.map(string.to_graphemes)

  let max_y = list.length(grid)

  let grid_dict =
    grid
    |> list.index_map(fn(line, y) {
      list.index_map(line, fn(point, x) { #(#(x, y), point == "#") })
    })
    |> list.flatten
    |> dict.from_list
    |> dict.filter(fn(_a, b) { b })

  let trees = dict.keys(grid_dict)

  list.fold(trees, 0, fn(acc, point) {
    acc
    + list.fold(trees, 0, fn(acc_2, tree) {
      let n_1 = tree.0 - point.0
      let n_2 = tree.1 - point.1
      case
        n_1 > 0
        && { n_2 == 0 || { part == 2 && n_2 >= 0 } }
        && point.1 + n_1 + n_2 < max_y
        && point.0 - n_2 >= 0
        && get_point(grid_dict, point.0 + n_1 - n_2, point.1 + n_2 + n_1)
        && get_point(grid_dict, point.0 - n_2, point.1 + n_1)
      {
        True -> acc_2 + 1
        _ -> acc_2
      }
    })
  })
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
