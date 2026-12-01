import "example.txt" as example : Str
import "input.txt" as input : Str

## Apply one rotation such as "L68" or "R48" to the dial position.
rotate : I64, Str -> I64
rotate = |position, line| {
	amount = I64.from_str(Str.drop_prefix(Str.drop_prefix(line, "L"), "R")) ?? 0
	delta = if (Str.starts_with(line, "L")) -amount else amount

	# mod_by (unlike rem_by) always returns a value in 0..99 for a divisor of 100
	I64.mod_by(position + delta, 100)
}

## Count how many rotations leave the dial pointing at 0.
solve : Str -> I64
solve = |text| {
	var $position = 50
	var $count = 0

	for raw_line in Str.split_on(text, "\n") {
		line = Str.trim(raw_line)
		if line != "" {
			$position = rotate($position, line)
			if $position == 0 {
				$count = $count + 1
			}
		}
	}

	$count
}

expect solve(example) == 3

main! = |_args| {
	echo!("${solve(input).to_str()}\n")
	Ok({})
}
