import gleam/int
import gleam/list
import gleam/option.{type Option, Some}
import gleam/regexp
import gleam/result
import gleam/set
import gleam/string

// warning: lots of instructions that aren't about shovels, tree pruning required.
pub fn solve(input: String, target: String) {
  let protocols = [
    #(
      regexp.from_string("(\\S+) is at ([0-9]+),([0-9]+)"),
      fn(matches: List(Option(String))) -> #(List(String), #(Int, Int)) {
        let assert Ok(Some(first)) = list.first(matches)
        let assert Ok(Some(second)) = list.first(list.drop(matches, 1))
        let assert Ok(num_second) = int.parse(second)
        let assert Ok(Some(third)) = list.last(matches)
        let assert Ok(num_third) = int.parse(third)

        #([first], #(num_second, num_third))
      },
    ),
    #(
      regexp.from_string("(\\S+) is ([+\\-][0-9]+),([+\\-][0-9]+) from (\\S+)"),
      fn(matches: List(Option(String))) -> #(List(String), #(Int, Int)) {
        let assert Ok(Some(first)) = list.first(matches)
        let assert Ok(Some(second)) = list.first(list.drop(matches, 1))
        let assert Ok(num_second) = int.parse(second)
        let assert Ok(Some(third)) = list.first(list.drop(matches, 2))
        let assert Ok(num_third) = int.parse(third)
        let assert Ok(Some(fourth)) = list.last(matches)

        #([first, fourth], #(num_second, num_third))
      },
    ),
    #(
      regexp.from_string("(\\S+) is between (\\S+) and (\\S+)"),
      fn(matches: List(Option(String))) -> #(List(String), #(Int, Int)) {
        let assert Ok(Some(first)) = list.first(matches)
        let assert Ok(Some(second)) = list.first(list.drop(matches, 1))
        let assert Ok(Some(third)) = list.last(matches)

        #([first, second, third], #(0, 0))
      },
    ),
  ]
  let first_list =
    input
    |> string.split("\n")
    |> list.map(fn(line) {
      protocols
      |> list.find_map(fn(protocol) {
        let assert Ok(re) = protocol.0
        case list.first(regexp.scan(re, line)) {
          Ok(regexp.Match(_, j)) -> {
            Ok(protocol.1(j))
          }
          _ -> Error(Nil)
        }
      })
    })
    |> list.map(fn(a) {
      let assert Ok(b) = a
      b
    })

  //  only bothering to detect twins of kind 'a between b,*' and 'a between *,c' for now
  let second_list =
    first_list
    |> list.fold([], fn(acc, rule) {
      case list.length(rule.0) == 3 {
        False -> acc
        True -> {
          let twins =
            list.filter(first_list, fn(other_rule) {
              other_rule != rule
              && list.length(other_rule.0) == 3
              && list.first(other_rule.0) == list.first(rule.0)
            })
            |> list.map(fn(other_rule) { list.drop(other_rule.0, 1) })

          let this_rule = list.drop(rule.0, 1)
          let assert Ok(a_1) = list.first(this_rule)
          let assert Ok(a_2) = list.last(this_rule)
          list.fold(twins, acc, fn(acc_2, other_rule) {
            let assert Ok(b_1) = list.first(other_rule)
            let assert Ok(b_2) = list.last(other_rule)
            case a_1, a_2, b_1, b_2 {
              a_1, a_2, b_1, b_2 if a_1 == b_1 && a_2 != b_2 ->
                list.append(acc_2, [#([a_2, b_2], #(0, 0))])
              a_1, a_2, b_1, b_2 if a_1 == b_2 && a_2 != b_1 ->
                list.append(acc_2, [#([a_2, b_1], #(0, 0))])
              a_1, a_2, b_1, b_2 if a_2 == b_1 && a_1 != b_2 ->
                list.append(acc_2, [#([a_1, b_2], #(0, 0))])
              a_1, a_2, b_1, b_2 if a_2 == b_2 && a_1 != b_1 ->
                list.append(acc_2, [#([a_1, b_1], #(0, 0))])
              _, _, _, _ -> acc_2
            }
          })
        }
      }
    })

  first_list
  |> list.append(second_list)
  |> make_tree(target, set.new(), _)
  |> result.unwrap(#(0, 0))
  |> fn(a) { int.to_string(a.0) <> "," <> int.to_string(a.1) }
  // parsing complete, now scan the list only for SHOVEL and its dependencies
}

// i wonder is caching needed...
pub fn make_tree(
  root: String,
  in_tree: set.Set(#(List(String), #(Int, Int))),
  guide: List(#(List(String), #(Int, Int))),
) -> Result(#(Int, Int), Nil) {
  let applicable_rules =
    guide
    |> list.filter(fn(rule) { list.contains(rule.0, root) })
    |> list.filter(fn(rule) { !set.contains(in_tree, rule) })

  // echo applicable_rules
  case list.find(applicable_rules, fn(rule) { list.length(rule.0) == 1 }) {
    Ok(rule) -> Ok(rule.1)
    Error(_) -> {
      // just try every rule until one doesn't result in a total dead end
      let out =
        list.find_map(applicable_rules, fn(rule) {
          case rule.0 {
            [i, other] if i == root -> {
              case make_tree(other, set.insert(in_tree, rule), guide) {
                Ok(p_2) -> Ok(#(p_2.0 + rule.1.0, p_2.1 + rule.1.1))
                Error(_) -> Error(Nil)
              }
            }
            [other, i] if i == root -> {
              case make_tree(other, set.insert(in_tree, rule), guide) {
                Ok(p_2) -> Ok(#(p_2.0 - rule.1.0, p_2.1 - rule.1.1))
                Error(_) -> Error(Nil)
              }
            }
            [a, b, c] if a == root -> {
              case make_tree(b, set.insert(in_tree, rule), guide) {
                Ok(p_2) ->
                  case make_tree(c, set.insert(in_tree, rule), guide) {
                    Ok(p_3) ->
                      Ok(#({ p_2.0 + p_3.0 } / 2, { p_2.1 + p_3.1 } / 2))
                    Error(_) -> Error(Nil)
                  }
                Error(_) -> Error(Nil)
              }
            }
            [a, b, c] if b == root -> {
              case make_tree(a, set.insert(in_tree, rule), guide) {
                Ok(p_2) ->
                  case make_tree(c, set.insert(in_tree, rule), guide) {
                    Ok(p_3) -> Ok(#(2 * p_2.0 - p_3.0, 2 * p_2.1 + p_3.1))
                    Error(_) -> Error(Nil)
                  }
                Error(_) -> Error(Nil)
              }
            }
            [a, b, c] if c == root -> {
              case make_tree(a, set.insert(in_tree, rule), guide) {
                Ok(p_2) ->
                  case make_tree(b, set.insert(in_tree, rule), guide) {
                    Ok(p_3) -> Ok(#(2 * p_2.0 - p_3.0, 2 * p_2.1 - p_3.1))
                    Error(_) -> Error(Nil)
                  }
                Error(_) -> Error(Nil)
              }
            }
            _ -> {
              echo "IMPOSSIBLE"
              Error(Nil)
            }
          }
        })
      case out {
        Ok(i) -> Ok(i)
        Error(a) -> {
          case set.size(in_tree) {
            n if n > 145 ->
              echo "Hit a brick wall for "
                <> root
                <> ", at a depth of "
                <> int.to_string(n)
            _ -> ""
          }
          Error(a)
        }
      }
    }
  }
}

pub type Tree {
  Node(List(Tree))
  Leaf(#(Int, Int))
}

pub fn pt_1(input: String) {
  solve(input, "SHOVEL")
}

pub fn pt_2(input: String) {
  solve(input, "X")
}
