import gleam/dict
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
  let has_match =
    line
    |> list.index_map(fn(char, i) { #(char, i % n) })
    |> list.fold_until(#(dict.new(), True), fn(acc, entry) {
      case entry.0, dict.get(acc.0, entry.1) {
        "?", _ -> list.Continue(acc)
        _, Ok(i) if i == entry.0 -> list.Continue(acc)
        _, Ok(_) -> list.Stop(#(acc.0, False))
        c, Error(_) -> {
          list.Continue(#(dict.insert(acc.0, entry.1, c), acc.1))
        }
      }
    })

  case has_match.1 {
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
