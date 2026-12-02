Day02 := [].{
	pattern = "roygbv".to_utf8()
	pattern_index = Dict.from_iter(pattern.iter().with_index().map(|(i, color)| (color, i)))
	start_color = 'r'
	furthest_first_rank = Dict.from_list(
		pattern
			.map(
				|color| {
					distance = distance_between(pattern_index, start_color, color).ok_or(0)
					(distance, color)
				},
			)
			.sort_by_reversed(|(distance, _)| distance)
			.map_with_index(|(_, color), index| (color, index)),
	)

	one : Str -> Try(Str, [KeyNotFound])
	one = |input| {
		program = input.trim().to_utf8()
		distance = total_distance(program)?
		Ok(distance.to_str())
	}
	expect one("obbvb")? == "16"
	expect one("roygbv")? == "11"
	expect one("vbgyor")? == "30"
	expect one("vvvvvv")? == "35"

	two : Str -> Try(Str, [KeyNotFound])
	two = |input| {
		program = input.trim().to_utf8()
		rearranged = rearrange(program, furthest_first_rank)
		distance = total_distance(rearranged)?
		Ok(distance.to_str())
	}
	expect two("rybryb")? == "32"
	expect two("vrvbvg")? == "33"
	expect two("groovyyoyo")? == "55"
	expect two("roygbvroygbvroygbv")? == "103"

	total_distance : List(U8) -> Try(U64, [KeyNotFound])
	total_distance = |program| {
		var $current = start_color
		var $distance = 0
		for instruction in program {
			step = distance_between(pattern_index, $current, instruction)?
			$current = instruction
			$distance = $distance + step
		}
		Ok($distance)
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
	expect distance_between(pattern_index, 'r', 'r')? == 6
	expect distance_between(pattern_index, 'r', 'o')? == 1
	expect distance_between(pattern_index, 'r', 'y')? == 2
	expect distance_between(pattern_index, 'o', 'y')? == 1
	expect distance_between(pattern_index, 'y', 'o')? == 5

	rearrange : List(U8), Dict(U8, U64) -> List(U8)
	rearrange = |program, rank| {
		program.sort_by(|instruction| rank.get(instruction).ok_or(0))
	}
	expect {
		actual = rearrange("rybryb".to_utf8(), furthest_first_rank)
		expected = "rrbbyy".to_utf8()
		actual == expected
	}
	expect {
		actual = rearrange("vrvbvg".to_utf8(), furthest_first_rank)
		expected = "rvvvbg".to_utf8()
		actual == expected
	}
}
