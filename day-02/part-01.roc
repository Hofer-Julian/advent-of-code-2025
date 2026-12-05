import "example.txt" as example : Str
import "input.txt" as input : Str

# Parse a range like "11-22" into its inclusive bounds
parse_range : Str -> Try((U64, U64), [InvalidRange(Str)])
parse_range = |range| {
	match range {
		"${low}-${high}" => {
			first = U64.from_str(low) ? |_| InvalidRange(range)
			last = U64.from_str(high) ? |_| InvalidRange(range)
			Ok((first, last))
		}
		_ => Err(InvalidRange(range))
	}
}

digit_count : U64 -> U64
digit_count = |number| number.to_str().count_utf8_bytes()

# Invalid IDs are a block of digits written twice, e.g. 6464 = 64 * 101.
# Instead of testing every number in the range, enumerate the blocks whose
# doubled form lands inside it: a k-digit block doubles to block * (10^k + 1).
doubled_ids_in : (U64, U64) -> List(U64)
doubled_ids_in = |(low, high)| {
	var $ids = []

	for length in digit_count(low)..=digit_count(high) {
		if length % 2 == 0 {
			block_length = length // 2
			multiplier = U64.pow(10, block_length) + 1

			# The block must have exactly `block_length` digits and keep the ID in range
			first_block = U64.pow(10, block_length - 1).max(low.div_ceil_by(multiplier))
			last_block = (U64.pow(10, block_length) - 1).min(high // multiplier)

			for block in first_block..=last_block {
				$ids = $ids.append(block * multiplier)
			}
		}
	}

	$ids
}

# Sum every invalid ID across all the comma-separated ranges
sum_invalid_ids : Str -> Try(U64, [InvalidRange(Str)])
sum_invalid_ids = |ranges| {
	var $total = 0

	for range in ranges.trim().split_on(",") {
		bounds = parse_range(range)?
		$total = $total + doubled_ids_in(bounds).sum()
	}

	Ok($total)
}

expect sum_invalid_ids(example) == Ok(1227775554)

main! = |_args| {
	total = sum_invalid_ids(input)?
	echo!("${total.to_str()}\n")
	Ok({})
}
