extends RefCounted
## What every file that describes things in the room needs. All of it takes the game as an argument.


## True the first time in a night.
static func _once(g, key: String) -> bool:
	if g.state.once.has(key):
		return false
	g.state.once[key] = true
	return true


static func _count(g, key: String) -> int:
	g.state.once[key] = g.state.once.get(key, 0) + 1
	return g.state.once[key]


## The nth line, or the last one for ever after.
static func _nth(n: int, lines: Array) -> String:
	return lines[mini(n, lines.size()) - 1]


## A line for `use` or `act` that only gets a remark.
static func _line(text: String, who := "you") -> Callable:
	return func(g, _a): g.say(who, text)


static func _no_power(g) -> bool:
	if g.state.power.console:
		return false
	g.sound("dead")
	g.say("you", "No power.")
	return true
