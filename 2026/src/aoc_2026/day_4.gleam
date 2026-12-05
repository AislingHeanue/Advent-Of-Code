import gleam/list
import gleam/string

pub fn pt_1(input: String) {
  input
  |> string.split("\n")
  |> list.fold(0, fn(acc, line) {
    let min =
      line
      |> string.to_graphemes
      |> find_min_n(1)

    acc + min
  })
}

pub fn find_min_n(line: List(String), n: Int) {
  let is_valid =
    line
    |> list.sized_chunk(n)
    |> list.transpose()
    |> list.all(fn(i_list) {
      list.fold_until(i_list, #("", True), fn(acc, char) {
        case acc.0, char {
          _, "?" -> list.Continue(acc)
          _, i if acc.0 == "" -> list.Continue(#(i, acc.1))
          _, i if acc.0 != i -> list.Stop(#(acc.0, False))
          _, _ -> list.Continue(acc)
        }
      }).1
    })
  case is_valid {
    True -> n
    False -> find_min_n(line, n + 1)
  }
}

pub fn pt_2(input: String) {
  input
  |> string.split("\n")
  |> string.join("")
  |> string.to_graphemes()
  |> find_min_n(1)
}
