class_name Quiet
extends RefCounted
## Small wrong things. They never change a puzzle, never make you wait and are never explained.
##
## LIST  id, weight, cooldown (nights before it may come again), when (conditions, all of them), secs, show (what the view does)
## when  from, to: minutes of the night      look_away: a spot you must not be looking at      ch: channel on the monitor
##       lit, dark, sitting: true or false      shut: a cover that must be shut      found: endings found at least
## Each night is drawn when it begins, by a generator seeded from the save, so the same save always gives the same night:
## none on the first, usually none or one, now and then two, never the same one twice in a night.
## g.quiet(id, item) says when to show one. The view may ignore any of them.
## World only asks in a calm moment (Pace.calm): nobody talking, nothing large about to happen.

const LIST := [
	{id = "clock_back", weight = 3, cooldown = 5, when = {from = 40, to = 330, look_away = "clock"}, secs = 3.0,
		show = "The second hand of the wall clock goes back three ticks, waits, and catches up."},
	{id = "chair_turned", weight = 2, cooldown = 8, when = {from = 60, to = 330, look_away = "chair", sitting = false}, secs = 0.0,
		show = "The empty chair faces the door. It stays like that until it is used."},
	{id = "fourth_lamp", weight = 2, cooldown = 6, when = {from = 30, to = 350, look_away = "lamps"}, secs = 2.5,
		show = "Beside the three lamps a fourth lights up in the blank metal, dim, and goes out. There is no lamp there."},
	{id = "sleeve", weight = 3, cooldown = 6, when = {from = 30, to = 350, look_away = "coat"}, secs = 0.0,
		show = "The coat has one hand in its pocket. For the rest of the night."},
	{id = "half_ring", weight = 3, cooldown = 4, when = {from = 70, to = 170, look_away = ""}, secs = 0.4,
		show = "The telephone begins to ring and thinks better of it. Half a ring, no light."},
	{id = "mug_turned", weight = 3, cooldown = 4, when = {from = 20, to = 350, look_away = "p_mug"}, secs = 0.0,
		show = "The handle of the mug on the shelf points the other way. Only if it is still there."},
	{id = "day_more", weight = 2, cooldown = 10, when = {from = 130, to = 350, look_away = "days"}, secs = 8.0,
		show = "The safety board says 0000. Next time you look it says 8395."},
	{id = "watch_now", weight = 2, cooldown = 10, when = {from = 200, to = 350, look_away = "painting"}, secs = 20.0,
		show = "The Founder's watch shows the time on the wall clock, for a while. Not between 08:00 and 08:30, which there is not."},
	{id = "paper_breath", weight = 2, cooldown = 6, when = {from = 90, to = 350, lit = true}, secs = 5.0,
		show = "The wallpaper by the lift moves out by a centimetre, slowly, and back. Once."},
	{id = "gerald_faces", weight = 3, cooldown = 5, when = {from = 30, to = 350, look_away = "tank"}, secs = 30.0,
		show = "Gerald hangs in the middle of the tank, quite still, facing the door."},
	{id = "slippers_stop", weight = 2, cooldown = 5, when = {from = 100, to = 290}, secs = 4.0,
		show = "Slippers behind the door, in step with the player: they stop one step after you do."},
	{id = "four_nods", weight = 2, cooldown = 6, when = {from = 60, to = 350, ch = 4}, secs = 2.0,
		show = "The snow on channel four thins. The guard in it nods, as if somebody had asked something. Snow."},
	{id = "your_face", weight = 1, cooldown = 15, when = {from = 160, to = 350, ch = 1, found = 12}, secs = 0.1,
		show = "For three frames channel one is taken from the front."},
	{id = "seam", weight = 1, cooldown = 20, when = {from = 60, to = 350, look_away = "handbook", found = 5}, secs = 6.0,
		show = "In the blank metal between the lamps and the book there is a seam that is not there. A thirteenth module. It closes."},
	{id = "stars_moved", weight = 1, cooldown = 12, when = {from = 60, to = 350, dark = true, found = 20}, secs = 0.0,
		show = "In the dark, the joined-up stars are the other way round. The next dark has them right again."},
	{id = "vend_again", weight = 2, cooldown = 6, when = {from = 30, to = 350, sold = true}, secs = 1.6,
		show = "The display of the vending machine lights up with the number of the last thing you ever bought, and goes out."},
	{id = "kettle_click", weight = 2, cooldown = 6, when = {from = 30, to = 350, look_away = "kettle"}, secs = 0.1,
		show = "The kettle clicks, as it does when it has boiled. It has not been on."},
	{id = "bulb_dips", weight = 3, cooldown = 3, when = {from = 20, to = 350, lit = true}, secs = 0.4,
		show = "The bulb loses an eighth of its light for a moment, as if something large had been switched on. Not here."},
]


static func plan(g) -> void:
	var s: Dictionary = g.state
	s.quiet = []
	if not g.panels or g.save.runs < 2:
		return
	var rng := RandomNumberGenerator.new()
	rng.seed = hash([g.save.runs, g.save.found.size(), "quiet"])
	var chance := rng.randf()
	for i in 0 if chance < 0.5 else 1 if chance < 0.92 else 2:
		var pool: Array = LIST.filter(func(x): return not _tired(g, x) and not s.quiet.any(func(q): return q.id == x.id))
		var pick: float = rng.randf() * pool.reduce(func(sum, x): return sum + x.weight, 0.0)
		for x: Dictionary in pool:
			pick -= x.weight
			if pick <= 0.0:
				s.quiet.append({id = x.id, at = rng.randf_range(x.when.from, x.when.to)})
				break


static func _tired(g, x: Dictionary) -> bool:
	return g.save.quiet.has(x.id) and g.save.runs - g.save.quiet[x.id] <= x.cooldown


static func tick(g) -> void:
	for q: Dictionary in g.state.quiet:
		if g.state.t < q.at:
			continue
		var x: Dictionary = item(q.id)
		if not fits(g, x.when):
			continue
		g.state.quiet.erase(q)
		g.save.quiet[q.id] = g.save.runs
		g.quiet.emit(q.id, x)
		return


static func item(id: String) -> Dictionary:
	return LIST.filter(func(x): return x.id == id)[0]


static func fits(g, when: Dictionary) -> bool:
	var s: Dictionary = g.state
	if s.t < when.from or s.t > when.to or s.menu != null or s.reading != null or s.visitor != null:
		return false
	for what: String in when:
		var want: Variant = when[what]
		match what:
			"look_away": if want != "" and s.gaze_at == want: return false
			"ch": if s.ch != want or not g.monitor_on(): return false
			"lit": if g.lights_on() != want: return false
			"dark": if g.dark() != want: return false
			"sitting": if s.sitting != want: return false
			"shut": if s.panels[want] > 0.0: return false
			"found": if g.found_count() < want: return false
			"sold": if g.save.sold == "": return false
	return true
