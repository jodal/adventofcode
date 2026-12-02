Day02 := [].{
	one : Str -> Try(Str, [NotFound])
	one = |input| {
		program = input.trim().to_utf8()
		var $waypoints = repeat_forever("roygbv").with_index().drop_first(1)
		var $distance = 0
		for next_wp in program {
			(($distance, _), $waypoints) = advance_to($waypoints, |(_, wp)| wp == next_wp)?
		}
		Ok($distance.to_str())
	}
	expect one("roygbv")? == "11"
	expect one("vbgyor")? == "30"
	expect one("vvvvvv")? == "35"

	two : Str -> Try(Str, [])
	two = |_input| {
		Ok((0).to_str())
	}

	repeat_forever : Str -> Iter(U8)
	repeat_forever = |input| Iter.custom(
		{ index: 0 },
		Err(Unknown),
		|{ index }| match input.to_utf8().get_wrap(index) {
			Ok(item) => Ok((item, { index: index + 1 }))
			Err(ListWasEmpty) => Err(NoMore)
		},
	)

	advance_to : Iter(a), (a -> Bool) -> Try((a, Iter(a)), [NotFound])
	advance_to = |it, condition| {
		match it.next() {
			One({ item, rest }) => if (condition(item)) Ok((item, rest)) else advance_to(rest, condition)
			Skip({ rest }) => advance_to(rest, condition)
			Done => Err(NotFound)
		}
	}
}
