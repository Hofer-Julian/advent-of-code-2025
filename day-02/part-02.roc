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

# Writing a k-digit block n times is the same as multiplying it by 1 0..01 0..01 ...,
# e.g. 3 copies of a 2-digit block: 121212 = 12 * 10101
repeat_multiplier : U64, U64 -> U64
repeat_multiplier = |block_length, copies| {
	(0..<copies).iter().map(|copy| U64.pow(10, block_length * copy)).sum()
}

# Invalid IDs are a block of digits repeated at least twice, e.g. 121212.
# Instead of testing every number in the range, enumerate the blocks whose
# repeated form lands inside it, for every way of splitting the digit count.
repeated_ids_in : (U64, U64) -> Set(U64)
repeated_ids_in = |(low, high)| {
	var $ids = Set.empty()

	for length in digit_count(low)..=digit_count(high) {
		for copies in 2..=length {
			if length % copies == 0 {
				block_length = length // copies
				multiplier = repeat_multiplier(block_length, copies)

				# The block must have exactly `block_length` digits and keep the ID in range
				first_block = U64.pow(10, block_length - 1).max(low.div_ceil_by(multiplier))
				last_block = (U64.pow(10, block_length) - 1).min(high // multiplier)

				# A Set, because e.g. 222222 is 2 x6, 22 x3 and 222 x2
				for block in first_block..=last_block {
					$ids = $ids.insert(block * multiplier)
				}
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
		ids = repeated_ids_in(parse_range(range)?)
		$total = $total + ids.fold(0, |sum, id| sum + id)
	}

	Ok($total)
}

expect repeat_multiplier(2, 3) == 10101
expect sum_invalid_ids(example) == Ok(4174379265)

main! = |_args| {
	total = sum_invalid_ids(input)?
	echo!("${total.to_str()}\n")
	Ok({})
}
