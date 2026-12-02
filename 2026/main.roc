app [main!] { pf: platform "https://github.com/roc-lang/basic-cli/releases/download/0.28.1/7brgwR8YUqfeGrkdfF1V4GPPN7DnP7ftqub9KcrTEZtr.tar.zst" }

import pf.Path
import pf.Stdout

import Day01
import Day02

main! = |args| {
	arg = args.get(0).map_err(|_| NeedInputFile)?
	path = Path.from_os_str(arg)
	input = Path.read_utf8!(path)?
	(one, two) = match path.filename() {
		Ok("input01.txt") | Ok("example01.txt") => (Day01.one(input)?, Day01.two(input)?)
		Ok("input02.txt") => (Day02.one(input)?, Day02.two(input)?)
		Ok(filename) => return Err(NotSolved(filename))
		Err(err) => return Err(err)
	}
	Stdout.line!("Part one: ${one}")?
	Stdout.line!("Part two: ${two}")?
	Ok({})
}
