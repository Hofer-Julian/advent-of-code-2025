import "example.txt" as example : Str
import "input.txt" as input : Str

# Each button is described by how much it adds to every joltage counter (0 or 1)
Machine : { buttons : List(List(U64)), joltages : List(U64) }

# A set of buttons each pressed once: how many presses that is, and what it adds
Combo : { presses : U64, added : List(U64) }

# Remembers the fewest presses for every joltage target solved so far
Memo : Dict(List(U64), Try(U64, [Unreachable]))

# Parse comma-separated numbers like "3,5,4,7"
parse_numbers : Str, Str -> Try(List(U64), [InvalidMachine(Str)])
parse_numbers = |numbers, line| {
	numbers
		.split_on(",")
		.map_try(|number| U64.from_str(number))
		.map_err(|_| InvalidMachine(line))
}

# Parse a line like "[.##.] (3) (1,3) (2) {3,5,4,7}"; the light diagram is not needed here
parse_machine : Str -> Try(Machine, [InvalidMachine(Str)])
parse_machine = |line| {
	match line.split_on(" ") {
		[_diagram, .. as wirings, requirements] => {
			joltages = match requirements {
				"{${numbers}}" => parse_numbers(numbers, line)?
				_ => return Err(InvalidMachine(line))
			}

			# Turn the counter indices of each button into an amount added per counter
			buttons = wirings.map_try(
				|wiring| match wiring {
					"(${numbers})" => {
						counters = parse_numbers(numbers, line)?
						added = joltages.map_with_index(|_, counter| counters.count_if(|wired| wired == counter))
						Ok(added)
					}
					_ => Err(InvalidMachine(line))
				},
			)?

			Ok({ buttons, joltages })
		}
		_ => Err(InvalidMachine(line))
	}
}

# Which counters are odd, as a key for grouping combos and targets
parity : List(U64) -> List(U64)
parity = |amounts| amounts.map(|amount| amount.rem_by(2))

# Add one more button press to a combo
press : Combo, List(U64) -> Combo
press = |{ presses, added }, button| {
	{ presses: presses + 1, added: added.map2(button, |amount, extra| amount + extra) }
}

# Every subset of the buttons pressed once each, grouped by the parity of what it adds
combos_by_parity : Machine -> Dict(List(U64), List(Combo))
combos_by_parity = |{ buttons, joltages }| {
	nothing_pressed = { presses: 0, added: joltages.map(|_| 0) }
	combos = buttons.fold(
		[nothing_pressed],
		|so_far, button| {
			with_button = so_far.map(|combo| press(combo, button))
			so_far.concat(with_button)
		},
	)

	combos.fold(
		Dict.empty(),
		|groups, combo| {
			groups.update(
				parity(combo.added),
				|group| match group {
					Ok(existing) => Ok(existing.append(combo))
					Err(Missing) => Ok([combo])
				},
			)
		},
	)
}

# Instead of an integer linear programming solver, this halves the problem repeatedly.
#
# Say the best solution presses each button some number of times. Every such count is
# its parity (0 or 1) plus an even number, so the solution splits into two parts:
#   - a combo: the buttons with an odd count, each pressed once, and
#   - the remaining presses, which come in pairs.
# The paired presses add an even amount to every counter, so the combo on its own must
# already make every counter's parity match the target. After the combo, what is left
# (target - added) is even everywhere, and the paired presses are just a solution for
# half of that, done twice. So we try every combo with the target's parity that does
# not overshoot it, and recurse on the halved remainder:
#
#     fewest(target) = min over matching combos of presses + 2 * fewest((target - added) / 2)
#
# Halving shrinks the targets quickly, and the memo avoids solving a target twice.
fewest_presses : Dict(List(U64), List(Combo)), List(U64), Memo -> (Try(U64, [Unreachable]), Memo)
fewest_presses = |combos, target, memo| {
	if target.all(|amount| amount == 0) {
		return (Ok(0), memo)
	}

	match memo.get(target) {
		Ok(known) => (known, memo)
		Err(KeyNotFound) => {
			var $memo = memo
			var $candidates = []

			for { presses, added } in combos.get(parity(target)) ?? [] {
				fits = target.map2(added, |amount, extra| extra <= amount).all(|ok| ok)
				if fits {
					half = target.map2(added, |amount, extra| (amount - extra) // 2)
					(rest, next_memo) = fewest_presses(combos, half, $memo)
					$memo = next_memo
					match rest {
						Ok(rest_presses) => {
							$candidates = $candidates.append(presses + 2 * rest_presses)
						}
						Err(Unreachable) => {}
					}
				}
			}

			best = $candidates.min().map_err(|_| Unreachable)
			(best, $memo.insert(target, best))
		}
	}
}

# Sum the fewest presses needed to set every machine's joltage counters
solve : Str -> Try(U64, [InvalidMachine(Str), Unreachable])
solve = |text| {
	var $total = 0
	for line in text.trim().split_on("\n") {
		machine = parse_machine(line)?
		(presses, _) = fewest_presses(combos_by_parity(machine), machine.joltages, Dict.empty())
		$total = $total + presses?
	}
	Ok($total)
}

expect solve(example) == Ok(33)

main! = |_args| {
	total = solve(input)?
	echo!("${total.to_str()}\n")
	Ok({})
}
