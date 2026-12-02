Seq := [].{
	advance_to : Iter(a), (a -> Bool) -> Try((a, Iter(a)), [NotFound])
	advance_to = |it, condition|
		match it.next() {
			One({ item, rest }) =>
				if (condition(item))
					Ok((item, rest))
				else
					advance_to(rest, condition)
			Skip({ rest }) => advance_to(rest, condition)
			Done => Err(NotFound)
		}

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

expect {
	(item, rest) = Seq.advance_to([1, 2, 3, 4].iter(), |n| n > 2)?
	item == 3 and List.from_iter(rest) == [4]
}
expect Seq.advance_to([1, 2, 3, 4].iter(), |n| n > 5).is_err()

expect Seq.cycle("abc".to_utf8()).take_first(9).collect() == "abcabcabc".to_utf8()
