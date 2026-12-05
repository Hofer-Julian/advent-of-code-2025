import "example.txt" as example : Str
import "input.txt" as input : Str

Position : (I64, I64)

# Collect the (row, column) position of every paper roll '@' in the grid
parse_rolls : Str -> Try(Set(Position), [InvalidRow(Str)])
parse_rolls = |grid| {
	var $rolls = Set.empty()

	for (row, line) in grid.trim().split_on("\n").iter().with_index() {
		for (column, cell) in line.to_utf8().iter().with_index() {
			match cell {
				'@' => {
					$rolls = $rolls.insert((row.to_i64_wrap(), column.to_i64_wrap()))
				}
				'.' => {}
				_ => return Err(InvalidRow(line))
			}
		}
	}

	Ok($rolls)
}

# The eight directions to the surrounding cells
directions : List(Position)
directions = [(-1, -1), (-1, 0), (-1, 1), (0, -1), (0, 1), (1, -1), (1, 0), (1, 1)]

# How many of the eight surrounding cells hold a roll
count_neighbours : Set(Position), Position -> U64
count_neighbours = |rolls, (row, column)| {
	directions.count_if(|(d_row, d_column)| rolls.contains((row + d_row, column + d_column)))
}

# A forklift can reach a roll when fewer than four rolls surround it
accessible_rolls : Set(Position) -> Set(Position)
accessible_rolls = |rolls| rolls.keep_if(|position| count_neighbours(rolls, position) < 4)

# Keep removing every reachable roll until none are reachable, counting the removals
count_removable : Str -> Try(U64, [InvalidRow(Str)])
count_removable = |grid| {
	var $rolls = parse_rolls(grid)?
	var $removed = 0
	var $reachable = accessible_rolls($rolls)

	while !$reachable.is_empty() {
		$removed = $removed + $reachable.len()
		$rolls = $rolls.difference($reachable)
		$reachable = accessible_rolls($rolls)
	}

	Ok($removed)
}

expect count_removable(example) == Ok(43)

main! = |_args| {
	removed = count_removable(input)?
	echo!("${removed.to_str()}\n")
	Ok({})
}
