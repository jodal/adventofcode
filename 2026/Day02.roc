import Input

Day02 := [].{
	one : Str -> Try(Str, [UnknownColor(Str)])
	one = |input| {
		program = parse(input)?
		distance = total_distance(program)
		Ok(distance.to_str())
	}
	expect one("rx") == Err(UnknownColor("x"))
	expect one("obbvb")? == "16"
	expect one("roygbv")? == "11"
	expect one("vbgyor")? == "30"
	expect one("vvvvvv")? == "35"

	two : Str -> Try(Str, [UnknownColor(Str)])
	two = |input| {
		program = parse(input)?
		rearranged = rearrange_furthest_first(program)
		distance = total_distance(rearranged)
		Ok(distance.to_str())
	}
	expect two("rybryb")? == "32"
	expect two("vrvbvg")? == "33"
	expect two("groovyyoyo")? == "55"
	expect two("roygbvroygbvroygbv")? == "103"
}

Color : [Red, Orange, Yellow, Green, Blue, Violet]

parse : Str -> Try(List(Color), [UnknownColor(Str)])
parse = |input|
	Input.chars(input).map_try(
		|char| match char {
			'r' => Ok(Red)
			'o' => Ok(Orange)
			'y' => Ok(Yellow)
			'g' => Ok(Green)
			'b' => Ok(Blue)
			'v' => Ok(Violet)
			other => Err(UnknownColor(Str.from_utf8_lossy([other])))
		},
	)

pattern_len : U64
pattern_len = 6

pattern_index : Color -> U64
pattern_index = |color|
	match color {
		Red => 0
		Orange => 1
		Yellow => 2
		Green => 3
		Blue => 4
		Violet => 5
	}

distance_between : Color, Color -> U64
distance_between = |from, to| {
	from_index = pattern_index(from)
	to_index = pattern_index(to)
	match from_index.order_relative_to(to_index) {
		Before => to_index - from_index
		Same => pattern_len
		After => to_index + pattern_len - from_index
	}
}
expect distance_between(Red, Red) == 6
expect distance_between(Red, Orange) == 1
expect distance_between(Red, Yellow) == 2
expect distance_between(Orange, Yellow) == 1
expect distance_between(Yellow, Orange) == 5

start_color : Color
start_color = Red

total_distance : List(Color) -> U64
total_distance = |program|
	program.fold(
		{ current: start_color, distance: 0 },
		|acc, instruction| {
			current: instruction,
			distance: acc.distance + distance_between(acc.current, instruction),
		},
	).distance

## Sort the program so that each instruction moves the robot as far as possible.
## The puzzle selects again before each move, but one sort from the start color
## gives the same order: the robot does all instructions of a color in sequence,
## and the next color in the sorted order is always the furthest remaining one.
rearrange_furthest_first : List(Color) -> List(Color)
rearrange_furthest_first = |program|
	program.sort_by_reversed(|instruction| distance_between(start_color, instruction))
expect {
	actual = rearrange_furthest_first([Red, Yellow, Blue, Red, Yellow, Blue])
	expected = [Red, Red, Blue, Blue, Yellow, Yellow]
	actual == expected
}
expect {
	actual = rearrange_furthest_first([Violet, Red, Violet, Blue, Violet, Green])
	expected = [Red, Violet, Violet, Violet, Blue, Green]
	actual == expected
}
