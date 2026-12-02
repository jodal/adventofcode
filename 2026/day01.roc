app [main!] { pf: platform "https://github.com/roc-lang/basic-cli/releases/download/0.28.1/7brgwR8YUqfeGrkdfF1V4GPPN7DnP7ftqub9KcrTEZtr.tar.zst" }

import pf.File
import pf.IOErr
import pf.OsStr
import pf.Stdout

ItemID : I16

main! : List(OsStr) => Try({}, [Exit(I32), Interrupted, StdoutErr(IOErr)])
main! = |_args| {
	reader = File.open_reader!("input01.txt").map_err(|_| Exit(1))?

	ids = reader.lines().collect!().map_try(
		|item| {
			str = item?
			ItemID.from_str(str)
		},
	).map_err(|_| Exit(2))?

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

	part_one = by_count.take_first(3).fold(1, |acc, (id, _)| acc * id.to_i64())
	part_two = by_count.take_last(3).fold(1, |acc, (id, _)| acc * id.to_i64())

	Stdout.line!("Part one: ${part_one.to_str()}")?
	Stdout.line!("Part two: ${part_two.to_str()}")?

	Ok({})
}
