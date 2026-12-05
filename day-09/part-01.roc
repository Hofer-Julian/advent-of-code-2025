import "example.txt" as example : Str
import "input.txt" as input : Str

Tile : { x : I64, y : I64 }

# Parse a line like "7,1" into the position of a red tile
parse_tile : Str -> Try(Tile, [InvalidTile(Str)])
parse_tile = |line| {
	parse_coordinate = |text| I64.from_str(text).map_err(|_| InvalidTile(line))

	match line {
		"${x},${y}" => Ok({ x: parse_coordinate(x)?, y: parse_coordinate(y)? })
		_ => Err(InvalidTile(line))
	}
}

# Number of tiles in the rectangle with these two opposite corners, both corners included
rectangle_area : Tile, Tile -> I64
rectangle_area = |a, b| {
	width = (a.x - b.x).abs() + 1
	height = (a.y - b.y).abs() + 1
	width * height
}

# Try every pair of red tiles as opposite corners and keep the largest rectangle
largest_rectangle : Str -> Try(I64, [InvalidTile(Str)])
largest_rectangle = |text| {
	tiles = text.trim().split_on("\n").map_try(parse_tile)?
	var $largest = 0

	for (index, a) in tiles.iter().with_index() {
		for b in tiles.drop_first(index + 1) {
			$largest = $largest.max(rectangle_area(a, b))
		}
	}

	Ok($largest)
}

expect largest_rectangle(example) == Ok(50)

main! = |_args| {
	area = largest_rectangle(input)?
	echo!("${area.to_str()}\n")
	Ok({})
}
