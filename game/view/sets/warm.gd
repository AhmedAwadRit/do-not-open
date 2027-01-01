extends Node
## Reads what the places behind the door need, in the background and a little at a time, so that no door has to wait for the disk.
## Chamber.warm(node) puts one of these under node; it goes away when it has finished.
const PEOPLE := ["guard", "other", "relief", "lab", "robe", "auditor", "guard_1961", "guard_1974", "guest_1", "guest_2", "guest_3", "guest_4"]
const DIR := "res://assets/models/people/"
var todo: Array[String] = []
var steps: Array[Callable] = []
var asked := ""
var kept := {}
var pause := 0
var sounds: Node ## whose files come first
func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS; Chamber.mats.kept = kept; if "snd" in get_parent(): sounds = get_parent().snd
	for s: String in Chamber.LIBS: todo.append("res://view/sets/%s.gd" % s) # the scripts of the places themselves: reading them took more than a second
	for s: String in ["place", "place_sky", "place_ball", "place_tea", "place_fire", "face", "tooth", "wet", "eye"]: todo.append("res://shaders/%s.gdshader" % s)
	for s: String in Chamber.SHEETS: todo.append("res://assets/models/%s.glb" % s)
	for s in ["mouth", "mouth_face", "eye", "guard", "figure"]: todo.append("res://assets/models/%s.glb" % s)
	todo.append(Mats.TEX + "w_noise.webp"); for s: String in Chamber.SCANS: todo.append(Mats.TEX + "w_%s_a.webp" % s); todo.append(Mats.TEX + "w_%s_b.webp" % s)
	for s in ["pics", "signs", "ceiling", "grid", "keys", "ogee", "orbs", "rockets", "sprig", "stripe", "tally"]: todo.append(Mats.TEX + "p_%s.webp" % s)
	for s in ["face_col", "face_nrm", "face_fold", "skin_nrm", "teeth_col", "teeth_nrm", "eye_white"]: for e in ["webp", "png", "jpg"]: todo.append(Mats.TEX + s + "." + e)
	if Place.puppets():
		todo.append(DIR + "moves.glb"); for s in "abcdefgt": todo.append(DIR + "head_%s.glb" % s)
		for s in ["uniform", "suit", "coat", "lab", "tunic", "tall"]: todo.append(DIR + "wear_%s.glb" % s)
	for s: String in Chamber.SHEETS: var n: String = Chamber.SHEETS[s].get_slice(" ", 0); steps.append(func() -> void: Chamber.sheet_of(n))
	if Place.puppets(): for k: String in PEOPLE: steps.append(_meet.bind(k))
func _process(_dt: float) -> void:
	if asked:
		if ResourceLoader.load_threaded_get_status(asked) == ResourceLoader.THREAD_LOAD_IN_PROGRESS: return
		kept[asked] = ResourceLoader.load_threaded_get(asked); asked = ""; return
	if todo.size() and (Chamber.reading or sounds and sounds.queue.size()): return
	while todo.size():
		var p: String = todo.pop_front(); if not ResourceLoader.exists(p): continue
		if ResourceLoader.has_cached(p): kept[p] = load(p); continue
		if ResourceLoader.load_threaded_request(p) == OK: asked = p; return
	pause -= 1; if pause > 0: return
	if steps.size(): pause = 12; steps.pop_front().call(); return
	queue_free()
## Somebody is built once out of sight, so that their clothes and hair are ready.
func _meet(k: String) -> void:
	var p: Node3D = load("res://view/person.gd").new(); add_child(p); p.position = Vector3(0, -40, 0); p.build(k, 1); get_tree().create_timer(0.3).timeout.connect(p.queue_free)
