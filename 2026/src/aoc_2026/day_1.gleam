import gleam/dict
import gleam/int
import gleam/list
import gleam/option
import gleam/result
import gleam/string

pub fn solve(input: String, part: Int) {
  input
  |> string.split("\n")
  |> list.map(int.parse)
  |> list.map(result.unwrap(_, 0))
  |> list.fold(dict.new(), fn(acc, key) {
    acc
    |> dict.upsert(key, fn(value) {
      value
      |> option.map(fn(i) { i + 1 })
      |> option.unwrap(1)
    })
  })
  |> dict.to_list
  |> list.sort(fn(a, b) {
    case part {
      1 -> int.compare(b.1, a.1)
      _ -> int.compare(a.1, b.1)
    }
  })
  |> list.take(3)
  |> list.fold(1, fn(a, b) { a * b.0 })
}

pub fn pt_1(input: String) {
  solve(input, 1)
}

pub fn pt_2(input: String) {
  solve(input, 2)
}
