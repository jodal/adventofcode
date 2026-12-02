Seq := [].{
	cycle : List(a) -> Iter(a)
	cycle = |input| Iter.custom(
		{ index: 0 },
		Err(Unknown),
		|{ index }| match input.get_wrap(index) {
			Ok(item) => Ok((item, { index: index + 1 }))
			Err(ListWasEmpty) => Err(NoMore)
		},
	)
}

expect Seq.cycle("abc".to_utf8()).take_first(9).collect() == "abcabcabc".to_utf8()
