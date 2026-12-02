import "example01.txt" as example : Str

Day01 := [].{
	ItemID : I16

	solve : Str -> Try((Str, Str), [BadNumStr])
	solve = |input| {
		ids = input.trim().split_on("\n").map_try(ItemID.from_str)?

		counts : Dict(ItemID, I16)
		counts = ids.fold(
			Dict.empty(),
			|acc, id| acc.update(
				id,
				|existing| match existing {
					Err(Missing) => Ok(1)
					Ok(value) => Ok(value + 1)
				},
			),
		)

		by_count = counts.to_list().sort_with_reversed(
			|(_, a), (_, b)| if (a < b)
				Before
			else if (a > b)
				After
			else Same,
		)

		one = by_count.take_first(3).fold(1, |acc, (id, _)| acc * id.to_i64())
		two = by_count.take_last(3).fold(1, |acc, (id, _)| acc * id.to_i64())

		Ok((one.to_str(), two.to_str()))
	}

	expect solve(example)? == ("186276", "193050")
}
