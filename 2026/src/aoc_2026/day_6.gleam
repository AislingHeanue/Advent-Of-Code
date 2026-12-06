import gleam/dict
import gleam/float
import gleam/int
import gleam/list
import gleam/option
import gleam/regexp
import gleam/result
import gleam/set
import gleam/string

pub fn get_graph(input: String) {
  let re = regexp.from_string("([0-9]+)\\-(.*)")
  let graph =
    input
    |> string.split("\n")
    |> list.fold(#(set.new(), set.new()), fn(acc, line) {
      let assert Ok(r) = re
      let assert Ok(match) = list.first(regexp.scan(r, line))
      let assert Ok(option.Some(first)) = list.first(match.submatches)
      let assert Ok(first_num) = int.parse(first)
      let assert Ok(option.Some(second)) = list.last(match.submatches)
      let to_add =
        second
        |> string.split(",")
        |> list.fold(#(set.insert(set.new(), first_num), set.new()), fn(acc, s) {
          let assert Ok(dest) = int.parse(s)
          case dest < first_num {
            True -> #(
              set.insert(acc.0, dest),
              set.insert(acc.1, #(dest, first_num)),
            )
            False -> #(
              set.insert(acc.0, dest),
              set.insert(acc.1, #(first_num, dest)),
            )
          }
        })

      #(set.union(acc.0, to_add.0), set.union(acc.1, to_add.1))
    })

  let full_edge_dict =
    graph.0
    |> set.fold(dict.new(), fn(acc, elem) {
      let dests =
        graph.1
        |> set.filter(fn(edge) { elem == edge.0 || elem == edge.1 })
        |> set.map(fn(edge) {
          case edge.0 == elem {
            True -> edge.1
            False -> edge.0
          }
        })
        |> set.to_list

      dict.insert(acc, elem, dests)
    })

  let size =
    graph.0
    |> set.size
    |> int.square_root
    |> result.unwrap(0.0)
    |> float.truncate

  let start =
    full_edge_dict
    |> dict.filter(fn(_k, v) { list.length(v) == 2 })
    |> dict.keys
    |> list.first()
    |> result.unwrap(0)

  let blanket =
    loop([#(start, #(0, 0))], [], set.new(), dict.new(), full_edge_dict).1

  #(blanket, size)
}

pub fn loop(
  go_right_queue: List(#(Int, #(Int, Int))),
  go_down_queue: List(#(Int, #(Int, Int))),
  checked: set.Set(Int),
  graph: dict.Dict(#(Int, Int), Int),
  edges: dict.Dict(Int, List(Int)),
) -> #(set.Set(Int), dict.Dict(#(Int, Int), Int)) {
  // baseline: update the checked list and the graph
  case list.first(go_right_queue) {
    // phase 1: scan to the right as much as possible, and add them to the go_down_queue
    Ok(node) -> {
      let checked_2 = set.insert(checked, node.0)
      let graph_2 = dict.insert(graph, node.1, node.0)

      let assert Ok(to_the_right) =
        edges
        |> dict.get(node.0)
        |> result.unwrap([])
        |> list.filter(fn(next) {
          !set.contains(checked_2, next)
          && edges
          |> dict.get(next)
          |> result.unwrap([])
          |> list.length
          < 4
        })
        |> list.first

      // if we've made it to a corner, end phase 1
      let neighbour_is_corner =
        edges
        |> dict.get(to_the_right)
        |> result.unwrap([])
        |> list.length
        == 2
      case neighbour_is_corner {
        False ->
          loop(
            [#(to_the_right, #(node.1.0 + 1, node.1.1))],
            list.append(go_down_queue, [node]),
            checked_2,
            graph_2,
            edges,
          )
        True ->
          loop(
            [],
            list.append(go_down_queue, [
              node,
              #(to_the_right, #(node.1.0 + 1, node.1.1)),
            ]),
            set.insert(checked_2, to_the_right),
            dict.insert(graph_2, #(node.1.0 + 1, node.1.1), to_the_right),
            edges,
          )
      }
    }
    // phase 2: scan down the go_down_queue, making sure its BFS and not DFS order
    Error(_) ->
      case list.first(go_down_queue) {
        Ok(node) -> {
          let checked_2 = set.insert(checked, node.0)
          let graph_2 = dict.insert(graph, node.1, node.0)

          let to_down =
            edges
            |> dict.get(node.0)
            |> result.unwrap([])
            |> list.filter(fn(next) {
              !set.contains(checked_2, next)
              && !list.any(go_down_queue, fn(elem) { elem.0 == next })
            })
            |> list.first

          case to_down {
            Ok(next) ->
              loop(
                go_right_queue,
                list.append(list.drop(go_down_queue, 1), [
                  #(next, #(node.1.0, node.1.1 + 1)),
                ]),
                checked_2,
                graph_2,
                edges,
              )
            Error(_) ->
              loop(
                go_right_queue,
                list.drop(go_down_queue, 1),
                checked_2,
                graph_2,
                edges,
              )
          }
        }
        Error(_) -> #(checked, graph)
      }
  }
}

fn update_position(
  pos: #(Int, Int),
  flip_x: Bool,
  flip_y: Bool,
  invert_axes: Bool,
  global_offset: #(Int, Int),
) {
  let new_pos = case flip_x, flip_y, invert_axes {
    True, True, True -> #(-pos.1, -pos.0)
    False, True, True -> #(pos.1, -pos.0)
    True, False, True -> #(-pos.1, pos.0)
    False, False, True -> #(pos.1, pos.0)
    True, True, False -> #(-pos.0, -pos.1)
    False, True, False -> #(pos.0, -pos.1)
    True, False, False -> #(-pos.0, pos.1)
    False, False, False -> #(pos.0, pos.1)
  }

  #(new_pos.0 + global_offset.0, new_pos.1 + global_offset.1)
}

pub fn pt_1(input: String) {
  let #(blanket, size) = get_graph(input)
  let assert Ok(out) = dict.get(blanket, #(size / 2, size / 2))
  out
}

pub fn pt_2(input: String) -> String {
  let #(blanket, size) = get_graph(input)

  let fixed_positions = case size {
    3 -> dict.from_list([#(1, #(11, 20)), #(2, #(10, 22)), #(3, #(12, 20))])
    _ -> dict.from_list([#(1, #(47, 30)), #(2, #(29, 59)), #(3, #(56, 35))])
  }
  let light_of_interest = case size {
    3 -> 7
    _ -> 2026
  }
  let trimmed_dict =
    dict.filter(blanket, fn(_k, v) {
      list.contains([1, 2, 3, light_of_interest], v)
    })
    |> dict.to_list
    |> list.map(fn(a) { #(a.1, a.0) })
    |> dict.from_list

  // echo trimmed_dict

  let pos_1 = result.unwrap(dict.get(trimmed_dict, 1), #(0, 0))
  let pos_2 = result.unwrap(dict.get(trimmed_dict, 2), #(0, 0))
  let pos_4 = result.unwrap(dict.get(trimmed_dict, light_of_interest), #(0, 0))
  let fix_1 = result.unwrap(dict.get(fixed_positions, 1), #(0, 0))
  let fix_2 = result.unwrap(dict.get(fixed_positions, 2), #(0, 0))

  let init_diff_1_2_x = fix_1.0 - fix_2.0
  let init_diff_1_2_y = fix_1.1 - fix_2.1
  let expected_diff_1_2_x = pos_1.0 - pos_2.0
  let expected_diff_1_2_y = pos_1.1 - pos_2.1

  let invert_axes = case init_diff_1_2_x - expected_diff_1_2_x {
    0 -> False
    i if i == 2 * init_diff_1_2_x -> False
    _ -> True
  }
  let flip_x = case invert_axes {
    False -> init_diff_1_2_x * expected_diff_1_2_x < 0
    True -> init_diff_1_2_x * expected_diff_1_2_y < 0
  }
  let flip_y = case invert_axes {
    False -> init_diff_1_2_y * expected_diff_1_2_y < 0
    True -> init_diff_1_2_y * expected_diff_1_2_x < 0
  }

  let global_offset = #(
    fix_1.0 - update_position(pos_1, flip_x, flip_y, invert_axes, #(0, 0)).0,
    fix_1.1 - update_position(pos_1, flip_x, flip_y, invert_axes, #(0, 0)).1,
  )

  let out = update_position(pos_4, flip_x, flip_y, invert_axes, global_offset)
  int.to_string(out.0) <> "," <> int.to_string(out.1)
}
