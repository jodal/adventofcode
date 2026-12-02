Day02 := [].{
	one : Str -> Try(Str, [UnknownColor(U8), KeyNotFound])
	one = |input| {
		program = parse(input)?
		distance = total_distance(program)?
		Ok(distance.to_str())
	}
	expect one("obbvb")? == "16"
	expect one("roygbv")? == "11"
	expect one("vbgyor")? == "30"
	expect one("vvvvvv")? == "35"

	two : Str -> Try(Str, [UnknownColor(U8), KeyNotFound])
	two = |input| {
		program = parse(input)?
		rearranged = rearrange(program, furthest_first_rank)
		distance = total_distance(rearranged)?
		Ok(distance.to_str())
	}
	expect two("rybryb")? == "32"
	expect two("vrvbvg")? == "33"
	expect two("groovyyoyo")? == "55"
	expect two("roygbvroygbvroygbv")? == "103"
}

Color : [Red, Orange, Yellow, Green, Blue, Violet]

start_color : Color
start_color = Red

pattern : List(Color)
pattern = [Red, Orange, Yellow, Green, Blue, Violet]

pattern_index : Dict(Color, U64)
pattern_index = Dict.from_iter(pattern.iter().with_index().map(|(i, color)| (color, i)))

parse : Str -> Try(List(Color), [UnknownColor(U8)])
parse = |input| {
	input.trim().to_utf8().map_try(
		|char| match char {
			'r' => Ok(Red)
			'o' => Ok(Orange)
			'y' => Ok(Yellow)
			'g' => Ok(Green)
			'b' => Ok(Blue)
			'v' => Ok(Violet)
			a => Err(UnknownColor(a))
		},
	)
}

furthest_first_rank : Dict(Color, U64)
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

distance_between : Dict(Color, U64), Color, Color -> Try(U64, [KeyNotFound])
distance_between = |indices, from, to| {
	from_index = indices.get(from)?
	to_index = indices.get(to)?
	match from_index.order_relative_to(to_index) {
		Before => Ok(to_index - from_index)
		Same => Ok(indices.len())
		After => Ok(to_index + indices.len() - from_index)
	}
}
expect distance_between(pattern_index, Red, Red)? == 6
expect distance_between(pattern_index, Red, Orange)? == 1
expect distance_between(pattern_index, Red, Yellow)? == 2
expect distance_between(pattern_index, Orange, Yellow)? == 1
expect distance_between(pattern_index, Yellow, Orange)? == 5

total_distance : List(Color) -> Try(U64, [KeyNotFound])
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

rearrange : List(Color), Dict(Color, U64) -> List(Color)
rearrange = |program, rank| {
	program.sort_by(|instruction| rank.get(instruction).ok_or(0))
}
expect {
	actual = rearrange([Red, Yellow, Blue, Red, Yellow, Blue], furthest_first_rank)
	expected = [Red, Red, Blue, Blue, Yellow, Yellow]
	actual == expected
}
expect {
	actual = rearrange([Violet, Red, Violet, Blue, Violet, Green], furthest_first_rank)
	expected = [Red, Violet, Violet, Violet, Blue, Green]
	actual == expected
}
