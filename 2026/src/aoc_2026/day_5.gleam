import gleam/dict
import gleam/int
import gleam/list
import gleam/option.{type Option, Some}
import gleam/regexp
import gleam/string

pub fn solve(input: String, part: Int) {
  let to_parse =
    input
    |> string.split(" ")

  let protocols = [
    #(
      regexp.from_string("\\[([0-9]+)\\]"),
      fn(matches: List(Option(String))) -> fn(String) -> String {
        let assert Ok(Some(first)) = list.first(matches)
        fn(acc) { string.append(acc, first) }
      },
    ),
    #(
      regexp.from_string("\\[\\*([0-9]+)\\]"),
      fn(matches: List(Option(String))) -> fn(String) -> String {
        let assert Ok(Some(first)) = list.first(matches)
        let assert Ok(num_first) = int.parse(first)
        fn(acc) {
          let assert Ok(num_acc) = int.parse(acc)
          int.to_string(num_acc * num_first)
        }
      },
    ),
    #(
      regexp.from_string("\\[/([0-9]+)\\]"),
      fn(matches: List(Option(String))) -> fn(String) -> String {
        let assert Ok(Some(first)) = list.first(matches)
        let assert Ok(num_first) = int.parse(first)
        fn(acc) {
          let assert Ok(num_acc) = int.parse(acc)
          int.to_string(num_acc / num_first)
        }
      },
    ),
    #(
      regexp.from_string("\\[([0-9]+)\\->([0-9]+)\\]"),
      fn(matches: List(Option(String))) -> fn(String) -> String {
        let assert Ok(Some(first)) = list.first(matches)
        let assert Ok(Some(second)) = list.first(list.drop(matches, 1))
        fn(acc) { string.replace(acc, first, second) }
      },
    ),
    #(regexp.from_string("\\[oct\\]"), fn(_matches: List(Option(String))) -> fn(
      String,
    ) -> String {
      fn(acc) {
        let assert Ok(num_acc) = int.parse(acc)
        int.to_base8(num_acc)
      }
    }),
    #(regexp.from_string("\\[bksp\\]"), fn(_matches: List(Option(String))) -> fn(
      String,
    ) -> String {
      fn(acc) {
        let out = string.drop_end(acc, 1)
        case out {
          "" -> "0"
          _ -> out
        }
      }
    }),
  ]

  let instructions =
    to_parse
    |> list.map(fn(group) {
      protocols
      |> list.fold_until(fn(_a) { echo "UNIMPLEMENTED" }, fn(acc, instruction) {
        let assert Ok(re) = instruction.0
        case list.first(regexp.scan(re, group)) {
          Ok(regexp.Match(_, j)) -> {
            let temp_result = instruction.1(j)
            list.Stop(temp_result)
          }
          _ -> list.Continue(acc)
        }
      })
    })

  loop(0, dict.new(), 0, instructions, part)
  |> dict.keys
  // |> list.sort(int.compare)
  |> fn(a) { list.fold(a, 0, fn(acc, num) { acc + num }) }
}

pub fn loop(
  next: Int,
  checked: dict.Dict(Int, Int),
  n: Int,
  instructions: List(fn(String) -> String),
  part: Int,
) -> dict.Dict(Int, Int) {
  case { n > 3 && part == 1 }, dict.get(checked, next) {
    True, _ -> checked
    False, Ok(i) if { i <= n || part == 2 } -> checked
    False, _ -> {
      let checked_2 = dict.insert(checked, next, n)
      let next_list =
        instructions
        |> list.map(fn(instruction) {
          let assert Ok(i) =
            next
            |> int.to_string
            |> instruction
            |> fn(temp_result) {
              case string.length(temp_result) > 4 {
                True -> int.to_string(next)
                False -> temp_result
              }
            }
            |> int.parse
          i
        })

      list.fold(next_list, checked_2, fn(acc, next_2) {
        loop(next_2, acc, n + 1, instructions, part)
      })
    }
  }
}

pub fn pt_1(input: String) {
  solve(input, 1)
}

pub fn pt_2(input: String) {
  solve(input, 2)
}
