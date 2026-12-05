import "example.txt" as example : Str
import "input.txt" as input : Str

# Split the manifold diagram into rows of bytes ('.', 'S' or '^')
parse_rows : Str -> List(List(U8))
parse_rows = |manifold| manifold.trim().split_on("\n").map(|line| line.to_utf8())

# Find the column where the particle enters the manifold
start_column : List(List(U8)) -> Try(U64, [MissingStart])
start_column = |rows| {
	top_row = rows.first() ? |_| MissingStart
	top_row.find_first_index(|cell| cell == 'S').map_err(|_| MissingStart)
}

# Record that `count` more timelines pass through `column`
add_timelines : Dict(U64, U64), U64, U64 -> Dict(U64, U64)
add_timelines = |timelines, column, count|
	timelines.update(
		column,
		|existing| match existing {
			Ok(previous) => Ok(previous + count)
			Err(Missing) => Ok(count)
		},
	)

# Carry the number of timelines per column down the manifold, row by row.
# Each splitter sends every timeline that reaches it both left and right,
# so the count above a splitter is added to both of its neighbours.
count_timelines : Str -> Try(U64, [MissingStart])
count_timelines = |manifold| {
	rows = parse_rows(manifold)
	var $timelines = Dict.single(start_column(rows)?, 1)

	for row in rows {
		var $next_timelines = Dict.empty()
		for (column, count) in $timelines {
			if row.get(column) == Ok('^') {
				if column > 0 {
					$next_timelines = add_timelines($next_timelines, column - 1, count)
				}
				$next_timelines = add_timelines($next_timelines, column + 1, count)
			} else {
				$next_timelines = add_timelines($next_timelines, column, count)
			}
		}
		$timelines = $next_timelines
	}

	Ok($timelines.values().sum())
}

expect count_timelines(example) == Ok(40)

main! = |_args| {
	timelines = count_timelines(input)?
	echo!("${timelines.to_str()}\n")
	Ok({})
}
