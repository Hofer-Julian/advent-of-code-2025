import "example.txt" as example : Str
import "input.txt" as input : Str

# Split the manifold diagram into rows of bytes ('.', 'S' or '^')
parse_rows : Str -> List(List(U8))
parse_rows = |manifold| manifold.trim().split_on("\n").map(|line| line.to_utf8())

# Find the column where the beam enters the manifold
start_column : List(List(U8)) -> Try(U64, [MissingStart])
start_column = |rows| {
	top_row = rows.first() ? |_| MissingStart
	top_row.find_first_index(|cell| cell == 'S').map_err(|_| MissingStart)
}

# Follow the beams down row by row, counting every time one hits a splitter.
# A beam that hits a splitter continues to the left and right of it; beams
# that end up in the same column merge into one.
count_splits : Str -> Try(U64, [MissingStart])
count_splits = |manifold| {
	rows = parse_rows(manifold)
	var $beams = Set.single(start_column(rows)?)
	var $splits = 0

	for row in rows {
		var $next_beams = Set.empty()
		for column in $beams {
			if row.get(column) == Ok('^') {
				$splits = $splits + 1
				if column > 0 {
					$next_beams = $next_beams.insert(column - 1)
				}
				$next_beams = $next_beams.insert(column + 1)
			} else {
				$next_beams = $next_beams.insert(column)
			}
		}
		$beams = $next_beams
	}

	Ok($splits)
}

expect count_splits(example) == Ok(21)

main! = |_args| {
	splits = count_splits(input)?
	echo!("${splits.to_str()}\n")
	Ok({})
}
