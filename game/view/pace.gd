## Keeps the picture smooth by itself: it reads what a picture costs the graphics card and, when that stays too long, draws the next ones a step smaller.
## A step bigger comes back only after a good while with room to spare, so the size does not go up and down. main._scale() multiplies its size with factor().
extends RefCounted
const STEPS: Array[float] = [1.0, 0.86, 0.74, 0.64, 0.55] ## each step saves about a quarter of the pixels
const WANT: Array[float] = [14.5, 14.5, 20.0, 28.0] ## milliseconds of the card for one picture, by level. A screen of 60 pictures a second allows 16.7; who asks for High or Ultra wants the looks, and gets 45 or 35
var step := 0; var ms := 0.0; var over := 0.0; var room := 0.0; var rest := 1.0 ## rest: after a change the numbers need a moment
var views: Array[RID] = []

func watch(v: Array[RID]) -> void:
	views = v; for r: RID in views: RenderingServer.viewport_set_measure_render_time(r, true)
func factor() -> float: return STEPS[step]
func reset() -> void: step = 0; over = 0.0; room = 0.0; rest = 1.5; ms = 0.0
## Milliseconds the card needed for the last picture, 0 when it does not tell.
func cost() -> float:
	var now := 0.0; for i in views.size(): now += RenderingServer.viewport_get_measured_render_time_gpu(views[i]) * (1.0 if i == 0 else 0.5) # the cameras draw every other picture or less
	return now
## One picture has passed. `limit`: pictures a second the player asked for (0: no limit). True when the size has changed.
func tick(dt: float, level: int, limit := 0) -> bool:
	var now := cost()
	if now <= 0.0: return false # this card does not tell
	return judge(now, dt, level, limit)
func judge(now: float, dt: float, level: int, limit := 0) -> bool:
	if rest > 0.0: rest -= dt; ms = now; return false
	ms = lerpf(ms, now, 1.0 - exp(-dt * 4.0)); var want := WANT[clampi(level, 0, 3)]; if limit > 0: want = maxf(want, 900.0 / limit)
	over = over + dt if ms > want * 1.12 else maxf(0.0, over - dt * 2.0); room = room + dt if ms < want * 0.66 else 0.0
	if over > 0.8 and step < STEPS.size() - 1:
		step += 2 if ms > want * 2.0 and step < STEPS.size() - 2 else 1; over = 0.0; room = 0.0; rest = 0.6; return true
	if room > 8.0 and step > 0: step -= 1; over = 0.0; room = 0.0; rest = 0.6; return true
	return false
