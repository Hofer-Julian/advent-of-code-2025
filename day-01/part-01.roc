import "example.txt" as example : Str
import "input.txt" as input : Str

# Turn the dial by one rotation like "L68" or "R48", wrapping around 0..99
turn = |dial, rotation| {
	clicks = I64.from_str(rotation.drop_prefix("L").drop_prefix("R")) ?? 0
	step = if (rotation.starts_with("L")) -clicks else clicks
	(dial + step).mod_by(100)
}

# Count how many rotations leave the dial pointing at 0
# (without this annotation the counter would default to a decimal and print "1158.0")
count_zeros : Str -> U64
count_zeros = |rotations| {
	var $dial = 50
	var $zeros = 0

	for rotation in rotations.trim().split_on("\n") {
		$dial = turn($dial, rotation)
		if $dial == 0 {
			$zeros = $zeros + 1
		}
	}

	$zeros
}

expect count_zeros(example) == 3

main! = |_args| {
	echo!("${count_zeros(input).to_str()}\n")
	Ok({})
}
