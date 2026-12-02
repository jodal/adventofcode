import "example01.txt" as example : Str

Day01 := [].{
	ItemID : I16

	one : Str -> Try(Str, [BadNumStr])
	one = |input| {
		ids = input.trim().split_on("\n").map_try(ItemID.from_str)?
		frequencies = count_frequency(ids)
		by_frequency = frequencies.to_list().sort_by_reversed(|(_, freq)| freq)
		top_3_product = by_frequency.take_first(3).fold(1, |acc, (id, _)| acc * id.to_i64())
		Ok(top_3_product.to_str())
	}
	expect one(example)? == "186276"

	two : Str -> Try(Str, [BadNumStr])
	two = |input| {
		ids = input.trim().split_on("\n").map_try(ItemID.from_str)?
		frequencies = count_frequency(ids)
		by_frequency = frequencies.to_list().sort_by_reversed(|(_, freq)| freq)
		bottom_3_product = by_frequency.take_last(3).fold(1, |acc, (id, _)| acc * id.to_i64())
		Ok(bottom_3_product.to_str())
	}
	expect two(example)? == "193050"
}

count_frequency : List(k) -> Dict(k, Dec)
	where [k.is_eq : k, k -> Bool, k.to_hash : k, Hasher -> Hasher]
count_frequency = |items| {
	items.fold(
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
