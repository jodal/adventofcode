import Counter
import Input
import "example01.txt" as example : Str

Day01 := [].{
	one : Str -> Try(Str, [BadInput(Str)])
	one = |input| {
		ids = parse(input)?
		product = Counter.from_list(ids)
			.least_to_most_common()
			.take_last(3)
			.fold(1, ID.times)
		Ok(product.to_str())
	}
	expect one(example)? == "186276"

	two : Str -> Try(Str, [BadInput(Str)])
	two = |input| {
		ids = parse(input)?
		product = Counter.from_list(ids)
			.least_to_most_common()
			.take_first(3)
			.fold(1, ID.times)
		Ok(product.to_str())
	}
	expect two(example)? == "193050"
}

ID : I32

parse : Str -> Try(List(ID), [BadInput(Str)])
parse = |input|
	Input.lines(input)
		.map_try(|line|
			ID.from_str(line).map_err(|_| BadInput(line)))
expect parse("12\nab") == Err(BadInput("ab"))
