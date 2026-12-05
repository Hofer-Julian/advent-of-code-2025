import "example.txt" as example : Str
import "input.txt" as input : Str

# Combine a problem's numbers with its operator ('+' or '*')
apply : U8, List(U64) -> Try(U64, [InvalidOperator(U8)])
apply = |operator, numbers| {
	match operator {
		'+' => Ok(numbers.sum())
		'*' => Ok(numbers.fold(1, |product, n| product * n))
		_ => Err(InvalidOperator(operator))
	}
}

# Read one character column top to bottom; an all-blank column separates two problems
read_column : List(List(U8)), U64 -> Try([Number(U64), Blank], [InvalidColumn(U64), InvalidNumber(Str)])
read_column = |rows, column| {
	# Lines can be ragged, so a missing character counts as a space
	digits = rows.map(|row| row.get(column) ?? ' ').drop_if(|char| char == ' ')
	if digits.is_empty() {
		return Ok(Blank)
	}

	text = Str.from_utf8(digits) ? |_| InvalidColumn(column)
	number = U64.from_str(text) ? |_| InvalidNumber(text)

	Ok(Number(number))
}

# Each character column holds one number, written top to bottom, and a problem is a run of
# such columns with its operator underneath. Leading spaces are significant, so only the
# end of the worksheet (the trailing newline) is trimmed. The order in which a problem's
# numbers are read does not matter, since + and * are commutative.
grand_total : Str -> Try(U64, [EmptyWorksheet, InvalidNumber(Str), InvalidOperator(U8), InvalidColumn(U64)])
grand_total = |worksheet| {
	lines = worksheet.trim_end().split_on("\n").map(Str.to_utf8)
	(digit_rows, operator_row) = match lines {
		[.. as digits, operators] => (digits, operators)
		[] => return Err(EmptyWorksheet)
	}

	width = lines.fold(0, |widest, line| widest.max(line.len()))

	var $total = 0
	var $numbers = []
	var $operator = ' '

	# The extra column past the right edge is blank and closes the last problem
	for column in 0..=width {
		match read_column(digit_rows, column)? {
			Number(n) => {
				$numbers = $numbers.append(n)
				$operator = match operator_row.get(column) {
					Ok(' ') | Err(OutOfBounds) => $operator
					Ok(op) => op
				}
			}
			Blank => {
				$total = $total + apply($operator, $numbers)?
				$numbers = []
				$operator = ' '
			}
		}
	}

	Ok($total)
}

expect grand_total(example) == Ok(3263827)

main! = |_args| {
	total = grand_total(input)?
	echo!("${total.to_str()}\n")
	Ok({})
}
