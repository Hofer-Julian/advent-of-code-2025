import "example.txt" as example : Str
import "input.txt" as input : Str

# Turn a bank like "8119" into its battery joltages [8, 1, 1, 9]
parse_bank : Str -> Try(List(U64), [InvalidBank(Str)])
parse_bank = |bank| {
	bank.to_utf8().map_try(
		|byte| {
			if byte >= '0' and byte <= '9' {
				Ok((byte - '0').to_u64())
			} else {
				Err(InvalidBank(bank))
			}
		},
	)
}

# Largest number made by switching on `count` batteries, keeping their order.
# Greedy: the earliest highest digit always wins the next position, as long as
# enough batteries are left after it to fill the remaining positions.
max_joltage : List(U64), U64 -> Try(U64, [BankTooShort(List(U64))])
max_joltage = |batteries, count| {
	var $remaining = batteries
	var $left_to_pick = count
	var $joltage = 0

	while $left_to_pick > 0 {
		$left_to_pick = $left_to_pick - 1

		# Keep `$left_to_pick` batteries in reserve for the later positions
		candidates = $remaining.drop_last($left_to_pick)
		best = candidates.max() ? |_| BankTooShort(batteries)
		position = candidates.find_first_index(|battery| battery == best) ? |_| BankTooShort(batteries)

		$joltage = $joltage * 10 + best
		$remaining = $remaining.drop_first(position + 1)
	}

	Ok($joltage)
}

# Sum the maximum joltage of every bank
total_joltage : Str -> Try(U64, [InvalidBank(Str), BankTooShort(List(U64))])
total_joltage = |banks| {
	var $total = 0

	for bank in banks.trim().split_on("\n") {
		batteries = parse_bank(bank)?
		$total = $total + max_joltage(batteries, 12)?
	}

	Ok($total)
}

expect total_joltage(example) == Ok(3121910778619)

main! = |_args| {
	total = total_joltage(input)?
	echo!("${total.to_str()}\n")
	Ok({})
}
