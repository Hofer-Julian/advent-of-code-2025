import "example.txt" as example : Str
import "input.txt" as input : Str

# Parse a rotation like "L68" or "R48" into a signed number of clicks
parse_step : Str -> Try(I64, [InvalidRotation(Str)])
parse_step = |rotation| {
	(sign, digits) = match rotation {
		"L${rest}" => (-1, rest)
		"R${rest}" => (1, rest)
		_ => return Err(InvalidRotation(rotation))
	}

	Ok(sign * (I64.from_str(digits) ? |_| InvalidRotation(rotation)))
}

# Count how many rotations leave the dial pointing at 0
count_zeros : Str -> Try(U64, [InvalidRotation(Str)])
count_zeros = |rotations| {
	var $dial = 50
	var $zeros = 0

	for rotation in rotations.trim().split_on("\n") {
		step = parse_step(rotation)?
		$dial = ($dial + step).mod_by(100)
		if $dial == 0 {
			$zeros = $zeros + 1
		}
	}

	Ok($zeros)
}

expect count_zeros(example) == Ok(3)

main! = |_args| {
	zeros = count_zeros(input)?
	echo!("${zeros.to_str()}\n")
	Ok({})
}
