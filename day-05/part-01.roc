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

# Parse an ingredient id like "17"
parse_id : Str -> Try(U64, [InvalidId(Str)])
parse_id = |line| U64.from_str(line).map_err(|_| InvalidId(line))

# Split the database into its range section and its id section
parse_database : Str -> Try((List(IdRange), List(U64)), [InvalidDatabase, InvalidRange(Str), InvalidId(Str)])
parse_database = |database| {
	{ before, after } = database.trim().split_first("\n\n") ? |_| InvalidDatabase

	ranges = before.split_on("\n").map_try(parse_range)?
	ids = after.split_on("\n").map_try(parse_id)?

	Ok((ranges, ids))
}

# An ingredient is fresh when any range contains its id
is_fresh : List(IdRange), U64 -> Bool
is_fresh = |ranges, id| ranges.any(|range| range.low <= id and id <= range.high)

# Count the available ingredient ids that are fresh
count_fresh : Str -> Try(U64, [InvalidDatabase, InvalidRange(Str), InvalidId(Str)])
count_fresh = |database| {
	(ranges, ids) = parse_database(database)?
	Ok(ids.count_if(|id| is_fresh(ranges, id)))
}

expect count_fresh(example) == Ok(3)

main! = |_args| {
	fresh = count_fresh(input)?
	echo!("${fresh.to_str()}\n")
	Ok({})
}
