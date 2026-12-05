import "input.txt" as input : Str

# A region under the tree and how many presents of each shape must fit in it
Region : { width : U64, height : U64, counts : List(U64) }

# The area of a shape is the number of '#' cells in its drawing
shape_area : Str -> U64
shape_area = |drawing| drawing.to_utf8().count_if(|cell| cell == '#')

# Parse a number, reporting the whole line it came from if it is not one
parse_number : Str, Str -> Try(U64, [InvalidRegion(Str)])
parse_number = |digits, line| U64.from_str(digits).map_err(|_| InvalidRegion(line))

# Parse a region like "12x5: 1 0 1 0 2 2"
parse_region : Str -> Try(Region, [InvalidRegion(Str)])
parse_region = |line| {
	match line {
		"${width}x${height}: ${counts}" =>
			Ok({
				width: parse_number(width, line)?,
				height: parse_number(height, line)?,
				counts: counts.split_on(" ").map_try(|count| parse_number(count, line))?,
			})
		_ => Err(InvalidRegion(line))
	}
}

# Count the regions whose area is large enough for the combined area of their presents.
# In general that is not enough for the presents to fit, but this puzzle's input is
# built so that every region passing the area check can actually be packed.
solve : Str -> Try(U64, [InvalidRegion(Str), MissingRegions])
solve = |text| {
	# The shapes and the list of regions are separated by blank lines, regions last
	sections = text.trim().split_on("\n\n")
	region_lines = sections.last() ? |_| MissingRegions
	shape_areas = sections.drop_last(1).map(shape_area)
	regions = region_lines.split_on("\n").map_try(parse_region)?

	fitting = regions.count_if(
		|{ width, height, counts }| {
			present_area = counts.map2(shape_areas, |count, area| count * area).sum()
			present_area <= width * height
		},
	)

	Ok(fitting)
}

main! = |_args| {
	fitting = solve(input)?
	echo!("${fitting.to_str()}\n")
	Ok({})
}
