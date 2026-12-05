import "example2.txt" as example : Str
import "input.txt" as input : Str

# Each device maps to the devices its outputs are connected to
Graph : Dict(Str, List(Str))

# Parse lines like "aaa: you hhh" into a graph
parse_graph : Str -> Try(Graph, [InvalidLine(Str)])
parse_graph = |text| {
	var $graph = Dict.empty()

	for line in text.trim().split_on("\n") {
		match line {
			"${device}: ${outputs}" => {
				$graph = $graph.insert(device, outputs.split_on(" "))
			}
			_ => return Err(InvalidLine(line))
		}
	}

	Ok($graph)
}

# Count the paths from `device` to `goal`, remembering the count for every device
# visited along the way so shared sub-paths are only explored once.
# The graph has no cycles, so every count is final once computed.
count_paths : Graph, Str, Str, Dict(Str, U64) -> (U64, Dict(Str, U64))
count_paths = |graph, device, goal, cache| {
	if device == goal {
		return (1, cache)
	}

	match cache.get(device) {
		Ok(known) => (known, cache)
		Err(KeyNotFound) => {
			outputs = graph.get(device) ?? []
			(total, filled_cache) = outputs.fold(
				(0, cache),
				|(sum, current_cache), output| {
					(paths, next_cache) = count_paths(graph, output, goal, current_cache)
					(sum + paths, next_cache)
				},
			)

			(total, filled_cache.insert(device, total))
		}
	}
}

# Count the paths that pass through the given devices in order, by multiplying
# the number of paths for each consecutive segment of the route
paths_along : Graph, List(Str) -> U64
paths_along = |graph, route| {
	match route {
		[from, to, .. as rest] => {
			(segment_paths, _) = count_paths(graph, from, to, Dict.empty())
			segment_paths * paths_along(graph, rest.prepend(to))
		}
		_ => 1
	}
}

# Count the paths from "svr" to "out" that visit both "dac" and "fft".
# Such a path visits them in one of two orders. The graph has no cycles,
# so at most one of the two orders is possible and the other count is zero.
solve : Str -> Try(U64, [InvalidLine(Str)])
solve = |text| {
	graph = parse_graph(text)?

	dac_first = paths_along(graph, ["svr", "dac", "fft", "out"])
	fft_first = paths_along(graph, ["svr", "fft", "dac", "out"])

	Ok(dac_first + fft_first)
}

expect solve(example) == Ok(2)

main! = |_args| {
	paths = solve(input)?
	echo!("${paths.to_str()}\n")
	Ok({})
}
