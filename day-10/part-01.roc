import "example.txt" as example : Str
import "input.txt" as input : Str

# Lights and buttons are bitmasks: bit i stands for indicator light i.
# Pressing a button toggles its lights, which is an XOR with its mask.
Machine : { goal : U64, buttons : List(U64) }

# The mask with only the given light switched on
bit : U64 -> U64
bit = |light| U64.pow(2, light)

# The mask with all the given lights switched on
mask_of : List(U64) -> U64
mask_of = |lights| lights.fold(0, |mask, light| mask.bitwise_or(bit(light)))

# Parse a light diagram like ".##." into the mask of lights that must be on
parse_goal : Str -> U64
parse_goal = |diagram| {
	diagram.to_utf8().fold_with_index(
		0,
		|mask, cell, light| if cell == '#' {
			mask.bitwise_or(bit(light))
		} else {
			mask
		},
	)
}

# Parse comma-separated numbers like "1,3"
parse_numbers : Str, Str -> Try(List(U64), [InvalidMachine(Str)])
parse_numbers = |numbers, line| {
	numbers
		.split_on(",")
		.map_try(|number| U64.from_str(number))
		.map_err(|_| InvalidMachine(line))
}

# Parse a line like "[.##.] (3) (1,3) (2) {3,5,4,7}"; the joltages are not needed here
parse_machine : Str -> Try(Machine, [InvalidMachine(Str)])
parse_machine = |line| {
	match line.split_on(" ") {
		[diagram, .. as wirings, _joltages] => {
			goal = match diagram {
				"[${lights}]" => parse_goal(lights)
				_ => return Err(InvalidMachine(line))
			}
			buttons = wirings.map_try(
				|wiring| match wiring {
					"(${lights})" => parse_numbers(lights, line).map_ok(mask_of)
					_ => Err(InvalidMachine(line))
				},
			)?

			Ok({ goal, buttons })
		}
		_ => Err(InvalidMachine(line))
	}
}

# Pressing a button twice cancels out, so each button is pressed at most once.
# Try every subset of buttons, built up one button at a time as
# (lights toggled, buttons pressed) pairs, and keep the cheapest that hits the goal.
fewest_presses : Machine -> Try(U64, [Unreachable])
fewest_presses = |{ goal, buttons }| {
	subsets = buttons.fold(
		[(0, 0)],
		|so_far, button| {
			with_button = so_far.map(|(lights, presses)| (lights.bitwise_xor(button), presses + 1))
			so_far.concat(with_button)
		},
	)

	subsets
		.keep_if(|(lights, _)| lights == goal)
		.map(|(_, presses)| presses)
		.min()
		.map_err(|_| Unreachable)
}

# Sum the fewest presses needed to configure every machine
solve : Str -> Try(U64, [InvalidMachine(Str), Unreachable])
solve = |text| {
	var $total = 0
	for line in text.trim().split_on("\n") {
		machine = parse_machine(line)?
		$total = $total + fewest_presses(machine)?
	}
	Ok($total)
}

expect solve(example) == Ok(7)

main! = |_args| {
	total = solve(input)?
	echo!("${total.to_str()}\n")
	Ok({})
}
