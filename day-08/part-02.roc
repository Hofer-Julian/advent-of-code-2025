import "example.txt" as example : Str
import "input.txt" as input : Str

# A junction box at a position in 3D space, numbered by its line in the input
JunctionBox : { id : U64, x : I64, y : I64, z : I64 }

# Two junction boxes and the squared distance between them
Pair : { first : JunctionBox, second : JunctionBox, distance : I64 }

# Parse a line like "162,817,812" into a junction box
parse_box : Str, U64 -> Try(JunctionBox, [InvalidJunctionBox(Str)])
parse_box = |line, id| {
	parse_coordinate = |text| I64.from_str(text).map_err(|_| InvalidJunctionBox(line))

	match line {
		"${x},${y},${z}" =>
			Ok({
				id,
				x: parse_coordinate(x)?,
				y: parse_coordinate(y)?,
				z: parse_coordinate(z)?,
			})
		_ => Err(InvalidJunctionBox(line))
	}
}

# Parse one junction box per line
parse_boxes : Str -> Try(List(JunctionBox), [InvalidJunctionBox(Str)])
parse_boxes = |text| {
	var $boxes = []
	for (id, line) in text.trim().split_on("\n").iter().with_index() {
		$boxes = $boxes.append(parse_box(line, id)?)
	}
	Ok($boxes)
}

# Comparing squared distances orders pairs the same way as real distances, without a square root
squared_distance : JunctionBox, JunctionBox -> I64
squared_distance = |a, b| {
	dx = a.x - b.x
	dy = a.y - b.y
	dz = a.z - b.z
	dx * dx + dy * dy + dz * dz
}

# Every pair of distinct junction boxes, closest first
pairs_by_distance : List(JunctionBox) -> List(Pair)
pairs_by_distance = |boxes| {
	var $pairs = []
	for (index, first) in boxes.iter().with_index() {
		for second in boxes.drop_first(index + 1) {
			$pairs = $pairs.append({ first, second, distance: squared_distance(first, second) })
		}
	}
	$pairs.sort_by(|pair| pair.distance)
}

# Keep connecting the closest pairs of junction boxes until they all form a
# single circuit, then multiply the X coordinates of the last pair connected.
#
# Every box starts in its own circuit, identified by the box's id. Connecting
# two boxes from different circuits moves the whole second circuit into the first.
last_connection_product : Str -> Try(I64, [InvalidJunctionBox(Str), OutOfBounds, NeverFullyConnected])
last_connection_product = |text| {
	boxes = parse_boxes(text)?
	var $circuit_of = boxes.map(|box| box.id)
	var $circuit_count = boxes.len()

	for pair in pairs_by_distance(boxes) {
		kept = $circuit_of.get(pair.first.id)?
		absorbed = $circuit_of.get(pair.second.id)?
		if kept != absorbed {
			$circuit_of = $circuit_of.map(|circuit| if (circuit == absorbed) kept else circuit)
			$circuit_count = $circuit_count - 1
			if $circuit_count == 1 {
				return Ok(pair.first.x * pair.second.x)
			}
		}
	}

	Err(NeverFullyConnected)
}

expect last_connection_product(example) == Ok(25272)

main! = |_args| {
	product = last_connection_product(input)?
	echo!("${product.to_str()}\n")
	Ok({})
}
