Counter(k) :: Dict(k, U64).{
	from_list : List(k) -> Counter
		where [k.is_eq : k, k -> Bool, k.to_hash : k, Hasher -> Hasher]
	from_list = |list|
		Counter.(
			list.fold(
				Dict.empty(),
				|acc, item| acc.update(
					item,
					|existing| match existing {
						Err(Missing) => Ok(1)
						Ok(value) => Ok(value + 1)
					},
				),
			),
		)

	least_to_most_common : Counter -> List(k)
	least_to_most_common = |Counter.(counts)|
		counts
			.to_list()
			.sort_by(|(_, count)| count)
			.map(|(item, _)| item)
}

expect Counter.from_list([1, 2, 1]).least_to_most_common() == [2, 1]
expect Counter.from_list(["a", "b", "b"]).least_to_most_common() == ["a", "b"]
