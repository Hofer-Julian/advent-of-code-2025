import "example.txt" as example : Str
import "input.txt" as input : Str

Tile : { x : I64, y : I64 }

# An axis-aligned region of tiles, edges included. Used both for candidate
# rectangles and for the (one tile wide) edges of the polygon.
Bounds : { left : I64, right : I64, top : I64, bottom : I64 }

# Parse a line like "7,1" into the position of a red tile
parse_tile : Str -> Try(Tile, [InvalidTile(Str)])
parse_tile = |line| {
	parse_coordinate = |text| I64.from_str(text).map_err(|_| InvalidTile(line))

	match line {
		"${x},${y}" => Ok({ x: parse_coordinate(x)?, y: parse_coordinate(y)? })
		_ => Err(InvalidTile(line))
	}
}

# The region spanned by two opposite corners
bounds_of : Tile, Tile -> Bounds
bounds_of = |a, b| {
	left: a.x.min(b.x),
	right: a.x.max(b.x),
	top: a.y.min(b.y),
	bottom: a.y.max(b.y),
}

# Number of tiles in a region, its border included
area : Bounds -> I64
area = |region| (region.right - region.left + 1) * (region.bottom - region.top + 1)

# The polygon's edges: each red tile is connected to the next, and the last one back to the first
polygon_edges : List(Tile) -> List(Bounds)
polygon_edges = |corners| {
	next_corners = corners.drop_first(1).concat(corners.take_first(1))
	corners.map2(next_corners, bounds_of)
}

# Ray casting from the point just inside the rectangle's top-left corner
# (left + ½, top + ½): cast a ray to the right and count the vertical edges it
# crosses. An odd count means the point lies inside the polygon.
top_left_is_inside : Bounds, List(Bounds) -> Bool
top_left_is_inside = |rectangle, edges| {
	crossings = edges.count_if(
		|edge| {
			is_vertical = edge.left == edge.right
			is_to_the_right = edge.left > rectangle.left
			spans_ray = edge.top <= rectangle.top and rectangle.top < edge.bottom
			is_vertical and is_to_the_right and spans_ray
		},
	)
	crossings % 2 == 1
}

# Does the edge pass through the inside of the rectangle (not just along its border)?
cuts_through : Bounds, Bounds -> Bool
cuts_through = |edge, rectangle|
	edge.right > rectangle.left
		and edge.left < rectangle.right
		and edge.bottom > rectangle.top
		and edge.top < rectangle.bottom

# A rectangle lies within the polygon if one of its inner points is inside and
# no polygon edge cuts through it
fits_inside : Bounds, List(Bounds) -> Bool
fits_inside = |rectangle, edges|
	top_left_is_inside(rectangle, edges) and !edges.any(|edge| cuts_through(edge, rectangle))

# Find the largest rectangle with red tiles in opposite corners that only covers
# red and green tiles, i.e. lies within the polygon traced by the red tiles.
largest_rectangle_inside : Str -> Try(I64, [InvalidTile(Str), NoRectangleFits])
largest_rectangle_inside = |text| {
	corners = text.trim().split_on("\n").map_try(parse_tile)?
	edges = polygon_edges(corners)

	var $rectangles = []
	for (index, a) in corners.iter().with_index() {
		for b in corners.drop_first(index + 1) {
			$rectangles = $rectangles.append(bounds_of(a, b))
		}
	}

	# Check the biggest rectangles first: the first one that fits is the answer
	largest = $rectangles.sort_by_reversed(area).find_first(|rectangle| fits_inside(rectangle, edges))
	largest.map_ok(area).map_err(|_| NoRectangleFits)
}

expect largest_rectangle_inside(example) == Ok(24)

main! = |_args| {
	area_inside = largest_rectangle_inside(input)?
	echo!("${area_inside.to_str()}\n")
	Ok({})
}
