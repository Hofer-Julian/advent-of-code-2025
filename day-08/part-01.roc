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

# Connect the `connections` closest pairs of junction boxes, then multiply the
# sizes of the three largest circuits.
#
# Every box starts in its own circuit, identified by the box's id. Connecting
# two boxes from different circuits moves the whole second circuit into the first.
largest_circuits_product : Str, U64 -> Try(U64, [InvalidJunctionBox(Str), OutOfBounds])
largest_circuits_product = |text, connections| {
	boxes = parse_boxes(text)?
	var $circuit_of = boxes.map(|box| box.id)

	for pair in pairs_by_distance(boxes).take_first(connections) {
		kept = $circuit_of.get(pair.first.id)?
		absorbed = $circuit_of.get(pair.second.id)?
		$circuit_of = $circuit_of.map(|circuit| if (circuit == absorbed) kept else circuit)
	}

	# How many boxes ended up in each circuit
	var $sizes = List.repeat(0, boxes.len())
	for circuit in $circuit_of {
		$sizes = $sizes.update(circuit, |size| size + 1)?
	}

	Ok($sizes.sort_reversed().take_first(3).iter().fold(1, |product, size| product * size))
}

expect largest_circuits_product(example, 10) == Ok(40)

main! = |_args| {
	product = largest_circuits_product(input, 1000)?
	echo!("${product.to_str()}\n")
	Ok({})
}
