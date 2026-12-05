import "example.txt" as example : Str
import "input.txt" as input : Str

# Split a line on runs of spaces
words : Str -> List(Str)
words = |line| line.split_on(" ").drop_if(Str.is_empty)

# Parse one whitespace-separated number
parse_number : Str -> Try(U64, [InvalidNumber(Str)])
parse_number = |word| U64.from_str(word).map_err(|_| InvalidNumber(word))

# Combine a problem's numbers with its operator ("+" or "*")
apply : Str, List(U64) -> Try(U64, [InvalidOperator(Str)])
apply = |operator, numbers| {
	match operator {
		"+" => Ok(numbers.sum())
		"*" => Ok(numbers.fold(1, |product, n| product * n))
		_ => Err(InvalidOperator(operator))
	}
}

# Each column of the worksheet is one problem: numbers on top, operator in the last row
grand_total : Str -> Try(U64, [EmptyWorksheet, InvalidNumber(Str), InvalidOperator(Str), MissingNumber(U64)])
grand_total = |worksheet| {
	(number_lines, operator_line) = match worksheet.trim().split_on("\n") {
		[.. as numbers, operators] => (numbers, operators)
		[] => return Err(EmptyWorksheet)
	}

	rows = number_lines.map_try(|line| words(line).map_try(parse_number))?

	var $total = 0
	for (column, operator) in words(operator_line).iter().with_index() {
		numbers = rows.map_try(|row| row.get(column)) ? |_| MissingNumber(column)
		$total = $total + apply(operator, numbers)?
	}

	Ok($total)
}

expect grand_total(example) == Ok(4277556)

main! = |_args| {
	total = grand_total(input)?
	echo!("${total.to_str()}\n")
	Ok({})
}
