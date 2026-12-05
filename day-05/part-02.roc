import "example.txt" as example : Str
import "input.txt" as input : Str

IdRange : { low : U64, high : U64 }

# Parse a fresh-ingredient range like "3-5"
parse_range : Str -> Try(IdRange, [InvalidRange(Str)])
parse_range = |line| {
	match line {
		"${low}-${high}" => {
			Ok({
				low: U64.from_str(low) ? |_| InvalidRange(line),
				high: U64.from_str(high) ? |_| InvalidRange(line),
			})
		}
		_ => Err(InvalidRange(line))
	}
}

# Parse the range section of the database (the ids after the blank line are not needed)
parse_ranges : Str -> Try(List(IdRange), [InvalidDatabase, InvalidRange(Str)])
parse_ranges = |database| {
	{ before, after: _ } = database.trim().split_first("\n\n") ? |_| InvalidDatabase

	ranges = before.split_on("\n").map_try(parse_range)?

	Ok(ranges)
}

# Sort the ranges by their start, then merge each one into the previous range when they overlap
merge_ranges : List(IdRange) -> List(IdRange)
merge_ranges = |ranges| {
	sorted = ranges.sort_by(|range| range.low)

	(first, rest) = match sorted {
		[head, .. as tail] => (head, tail)
		[] => return []
	}

	var $merged = []
	var $current = first

	for range in rest {
		if range.low <= $current.high {
			$current = { ..$current, high: $current.high.max(range.high) }
		} else {
			$merged = $merged.append($current)
			$current = range
		}
	}

	$merged.append($current)
}

# Count how many ids are covered by at least one fresh range
count_fresh_ids : Str -> Try(U64, [InvalidDatabase, InvalidRange(Str)])
count_fresh_ids = |database| {
	ranges = parse_ranges(database)?

	# After merging the ranges are disjoint, so their sizes simply add up
	total = merge_ranges(ranges).map(|range| range.high - range.low + 1).sum()

	Ok(total)
}

expect count_fresh_ids(example) == Ok(14)

main! = |_args| {
	fresh = count_fresh_ids(input)?
	echo!("${fresh.to_str()}\n")
	Ok({})
}
