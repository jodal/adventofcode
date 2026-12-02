Day02 := [].{
	waypoints = "roygbv".to_utf8()
	waypoint_indices = Dict.from_iter(waypoints.iter().with_index().map(|(i, wp)| (wp, i)))

	one : Str -> Try(Str, [NotFound])
	one = |input| {
		program = input.trim().to_utf8()
		distance = execute(program)?
		Ok(distance.to_str())
	}
	expect one("obbvb")? == "16"
	expect one("roygbv")? == "11"
	expect one("vbgyor")? == "30"
	expect one("vvvvvv")? == "35"

	two : Str -> Try(Str, [NotFound])
	two = |input| {
		program = input.trim().to_utf8()
		optimized = optimize(program)?
		distance = execute(optimized)?
		Ok(distance.to_str())
	}
	expect two("rybryb")? == "32"
	expect two("vrvbvg")? == "33"
	expect two("groovyyoyo")? == "55"
	expect two("roygbvroygbvroygbv")? == "103"

	execute : List(U8) -> Try(U64, [NotFound])
	execute = |program| {
		var $waypoints = repeat_forever(waypoints).with_index().drop_first(1)
		var $distance = 0
		for next_wp in program {
			(($distance, _), $waypoints) = advance_to($waypoints, |(_, wp)| wp == next_wp)?
		}
		Ok($distance)
	}

	optimize : List(U8) -> Try(List(U8), [])
	optimize = |program| {
		var $optimized = []
		var $rest = program

		var $cur = 'r'.U8
		var $candidates = waypoints
			.map(
				|wp| {
					distance = distance_between(waypoint_indices, $cur, wp).ok_or(0)
					(distance, wp)
				},
			)
			.sort_by_reversed(|(d, _)| d)
			.map(|(_, wp)| wp)
		for candidate in $candidates {
			condition = |op| op == candidate
			match $rest.find_first(condition) {
				Ok(_) => {
					$optimized = $optimized.concat($rest.keep_if(condition))
					$rest = $rest.drop_if(condition)
				}
				Err(_) => {}
			}
		}

		Ok($optimized)
	}
	expect {
		actual = optimize("rybryb".to_utf8())?
		expected = "rrbbyy".to_utf8()
		actual == expected
	}
	expect {
		actual = optimize("vrvbvg".to_utf8())?
		expected = "rvvvbg".to_utf8()
		actual == expected
	}

	distance_between : Dict(U8, U64), U8, U8 -> Try(U64, [KeyNotFound])
	distance_between = |indices, from, to| {
		from_index = indices.get(from)?
		to_index = indices.get(to)?
		match from_index.order_relative_to(to_index) {
			Before => Ok(to_index - from_index)
			Same => Ok(indices.len())
			After => Ok(to_index + indices.len() - from_index)
		}
	}
	expect distance_between(waypoint_indices, 'r', 'r')? == 6
	expect distance_between(waypoint_indices, 'r', 'o')? == 1
	expect distance_between(waypoint_indices, 'r', 'y')? == 2
	expect distance_between(waypoint_indices, 'o', 'y')? == 1
	expect distance_between(waypoint_indices, 'y', 'o')? == 5

	repeat_forever : List(U8) -> Iter(U8)
	repeat_forever = |input| Iter.custom(
		{ index: 0 },
		Err(Unknown),
		|{ index }| match input.get_wrap(index) {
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
