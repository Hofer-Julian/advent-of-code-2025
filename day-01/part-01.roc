import "example.txt" as example : Str
import "input.txt" as input : Str

# Turn the dial by one rotation like "L68" or "R48", wrapping around 0..99
turn : I64, Str -> I64
turn = |dial, rotation| {
	clicks = match rotation.drop_prefix("L").drop_prefix("R") |> I64.from_str {
		Ok(number) => number
		Err(_) => crash "Invalid rotation: ${rotation}"
	}
	step = if (rotation.starts_with("L")) -clicks else clicks
	(dial + step).mod_by(100)
}

# Count how many rotations leave the dial pointing at 0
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
	answer = count_zeros(input)
	echo!("${answer.to_str()}\n")
	Ok({})
}
