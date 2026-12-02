import "example01.txt" as example : Str

Day01 := [].{
	one : Str -> Try(Str, [BadInput(Str)])
	one = |input| {
		ids = parse(input)?
		product = least_to_most_common(ids)
			.take_last(3)
			.fold(1, ID.times)
		Ok(product.to_str())
	}
	expect one(example)? == "186276"

	two : Str -> Try(Str, [BadInput(Str)])
	two = |input| {
		ids = parse(input)?
		product = least_to_most_common(ids)
			.take_first(3)
			.fold(1, ID.times)
		Ok(product.to_str())
	}
	expect two(example)? == "193050"
}

ID : I32

parse : Str -> Try(List(ID), [BadInput(Str)])
parse = |input| {
	input
		.trim()
		.split_on("\n")
		.map_try(|line| ID.from_str(line).map_err(|_| BadInput(line)))
}
expect parse("12\nab") == Err(BadInput("ab"))

least_to_most_common : List(k) -> List(k)
	where [k.is_eq : k, k -> Bool, k.to_hash : k, Hasher -> Hasher]
least_to_most_common = |list| {
	count_frequency(list)
		.to_list()
		.sort_by(|(_, count)| count)
		.map(|(item, _)| item)
}

count_frequency : List(k) -> Dict(k, U64)
	where [k.is_eq : k, k -> Bool, k.to_hash : k, Hasher -> Hasher]
count_frequency = |list| {
	list.fold(
		Dict.empty(),
		|acc, item| acc.update(
			item,
			|existing| match existing {
				Err(Missing) => Ok(1)
				Ok(value) => Ok(value + 1)
			},
		),
	)
}
