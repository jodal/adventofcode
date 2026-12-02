Input := [].{
	lines : Str -> List(Str)
	lines = |input| input.trim().split_on("\n")

	chars : Str -> List(U8)
	chars = |input| input.trim().to_utf8()
}

expect Input.lines("ab\ncd") == ["ab", "cd"]
expect Input.lines("ab\ncd\n") == ["ab", "cd"]

expect Input.chars("ab") == ['a', 'b']
expect Input.chars("ab\n") == ['a', 'b']
