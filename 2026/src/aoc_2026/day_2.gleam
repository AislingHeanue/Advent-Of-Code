import gleam/dict
import gleam/list
import gleam/option
import gleam/result
import gleam/string

// roygbv*
pub fn pt_1(input: String) {
  let offsets =
    dict.from_list([
      #("r", 1),
      #("o", 2),
      #("y", 3),
      #("g", 4),
      #("b", 5),
      #("v", 0),
    ])

  input
  |> string.to_graphemes
  |> list.fold(1, fn(acc, colour) {
    let new_index =
      offsets
      |> dict.get(colour)
      |> result.unwrap(0)

    acc + clamp(new_index - { acc % 6 })
  })
  |> fn(distance) { distance - 1 }
}

pub fn clamp(i: Int) {
  case i {
    i if i <= 6 && i >= 1 -> i
    _ -> clamp(move_by_6(i))
  }
}

pub fn move_by_6(i: Int) {
  case i {
    i if i > 6 -> i - 6
    i if i < 1 -> i + 6
    _ -> i
  }
}

pub fn pt_2(input: String) {
  let counts =
    input
    |> string.to_graphemes()
    |> list.fold(dict.new(), fn(acc, key) {
      acc
      |> dict.upsert(key, fn(value) {
        value
        |> option.map(fn(i) { i + 1 })
        |> option.unwrap(1)
      })
    })

  ["o", "y", "g", "b", "v", "r"]
  |> list.reverse
  |> list.fold("", fn(acc, el) {
    let suffix =
      counts
      |> dict.get(el)
      |> result.unwrap(0)
      |> string.repeat(el, _)

    string.append(acc, suffix)
  })
  |> pt_1
}
