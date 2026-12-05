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

# How many clicks of one rotation land on 0.
# Turning right from `dial`, the first 0 is `100 - dial` clicks away; turning left it is
# `dial` clicks away. Measuring from the last 0 "behind" us, every full 100 clicks hits a 0.
zeros_passed : I64, I64 -> I64
zeros_passed = |dial, step| {
	behind_last_zero = if (step > 0) dial else (100 - dial).mod_by(100)
	(behind_last_zero + step.abs()) // 100
}

# Count every click (not just the rotation's final position) that leaves the dial at 0
count_zero_clicks : Str -> Try(I64, [InvalidRotation(Str)])
count_zero_clicks = |rotations| {
	var $dial = 50
	var $zeros = 0

	for rotation in rotations.trim().split_on("\n") {
		step = parse_step(rotation)?
		$zeros = $zeros + zeros_passed($dial, step)
		$dial = ($dial + step).mod_by(100)
	}

	Ok($zeros)
}

expect count_zero_clicks(example) == Ok(6)
expect zeros_passed(50, 1000) == 10
expect zeros_passed(0, -5) == 0
expect zeros_passed(5, -5) == 1

main! = |_args| {
	zeros = count_zero_clicks(input)?
	echo!("${zeros.to_str()}\n")
	Ok({})
}
