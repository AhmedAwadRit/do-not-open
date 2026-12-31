class_name Person extends Node3D
## Somebody. One skeleton for all; a head, clothes and colours make the person.
##   var p := Person.new(); add_child(p); p.build("guard")
##   every frame: p.global_position = where; p.drive(velocity, yaw, pitch, dt)      yaw 0 faces +Z
## Without drive() they look after themselves: whoever moves or turns the node makes them walk or step.
## Feet stand where they were put until they have to step, whatever moves the body.

const DIR := "res://assets/models/people/"
const V_BODY := 2
## head, clothes, height, colours: shirt or suit, trousers. Everybody here is made up.
const CAST := {
	"guard": {"head": "a", "wear": "uniform", "shirt": "#a9bfd6", "legs": "#1d222d"},
	"other": {"tape": 5, "head": "b", "wear": "uniform", "shirt": "#e0b4b6", "legs": "#4a1c26", "size": 0.985},
	"figure": {"head": "t", "wear": "tall", "suit": "#17181b", "legs": "#131416", "wet": 0.85, "still": true},
	"founder": {"head": "e", "wear": "suit", "suit": "#2b2724", "legs": "#26231f", "size": 1.02},
	"auditor": {"head": "f", "wear": "suit", "suit": "#4b4f55", "legs": "#43474d", "size": 1.0},
	"inspector": {"head": "c", "wear": "suit", "suit": "#1f2836", "legs": "#1c2430", "size": 1.05},
	"relief": {"tape": 3, "head": "g", "wear": "uniform", "shirt": "#a9bfd6", "legs": "#1d222d", "size": 0.98},
	"guard_1961": {"tape": 0, "head": "c", "wear": "tunic", "suit": "#26302f", "legs": "#222b2a", "size": 1.04, "cap": true},
	"guard_1974": {"tape": 1, "head": "f", "wear": "uniform", "shirt": "#c9bd9a", "legs": "#3a3226", "size": 1.03, "cap": true},
	"cleaner": {"head": "d", "wear": "lab", "suit": "#6c8ba6", "legs": "#35383d", "size": 0.95},
	"lab": {"head": "d", "wear": "lab", "suit": "#e6e8e4", "legs": "#2b2e36", "size": 0.97},
	"robe": {"head": "c", "wear": "lab", "suit": "#5a1520", "legs": "#1a1012"},
	"officer": {"tape": 7, "head": "f", "wear": "tunic", "suit": "#141d36", "legs": "#121a30", "size": 1.02, "cap": true},
	"officer_2": {"tape": 7, "head": "c", "wear": "tunic", "suit": "#141d36", "legs": "#121a30", "size": 1.04, "cap": true},
	"soldier": {"tape": 7, "head": "c", "wear": "tunic", "suit": "#4a5632", "legs": "#3e4829"},
	"keith": {"tape": 6, "head": "e", "wear": "uniform", "shirt": "#d08a4e", "legs": "#2a2d33", "size": 0.98},
	"starter": {"tape": 4, "head": "b", "wear": "uniform", "shirt": "#b4c9df", "legs": "#1d222d", "size": 0.985},
	"pyjamas": {"head": "g", "wear": "lab", "suit": "#56688c", "legs": "#8c9cb6", "size": 0.98},
	"workman": {"head": "f", "wear": "lab", "suit": "#776744", "legs": "#3a3833"},
	"workman_2": {"head": "g", "wear": "lab", "suit": "#776744", "legs": "#2f3238", "size": 0.98},
	"commuter": {"head": "d", "wear": "lab", "suit": "#6a2232", "legs": "#1d1b1f", "size": 0.95},
	"child_1": {"head": "g", "wear": "lab", "suit": "#d9a51b", "legs": "#29303e", "size": 0.60, "child": 1.30},
	"child_2": {"head": "b", "wear": "lab", "suit": "#d9a51b", "legs": "#3a2f38", "size": 0.57, "child": 1.32},
	"child_3": {"head": "a", "wear": "lab", "suit": "#c4472e", "legs": "#29303e", "size": 0.62, "child": 1.29},
	"child_4": {"head": "f", "wear": "lab", "suit": "#d9a51b", "legs": "#2d3a33", "size": 0.58, "child": 1.31},
	"guest_1": {"head": "g", "wear": "suit", "suit": "#3b1f2a", "legs": "#1a1718", "size": 0.98},
	"guest_2": {"head": "c", "wear": "suit", "suit": "#15161a", "legs": "#15161a", "size": 1.05},
	"guest_3": {"head": "d", "wear": "suit", "suit": "#4a4636", "legs": "#2a2822", "size": 0.95},
	"guest_4": {"head": "e", "wear": "suit", "suit": "#20283a", "legs": "#1d2434", "size": 1.02},
}
## hair colour, share of grey hairs, iris
const LOOK := {"a": ["#2e241c", 0.25, "grey"], "b": ["#251a14", 0.1, "brown"], "c": ["#0d0b0a", 0.35, "brown"], "d": ["#8d8782", 0.0, "blue"], "e": ["#8f8b86", 0.0, "grey"], "f": ["#14110f", 0.05, "brown"], "g": ["#0f0c0b", 0.0, "brown"], "t": ["#0e0d0d", 0.0, "grey"]}
const LOCO := {"idle": Vector2.ZERO, "walk": Vector2(0, 1.267), "walk_back": Vector2(0, -0.765), "strafe_l": Vector2(0.587, 0), "strafe_r": Vector2(-0.488, 0), "hurry": Vector2(0, 2.543)}
const LOW := {"crouch": Vector2.ZERO, "crouch_walk": Vector2(0, 0.74), "crouch_back": Vector2(0, -0.666)}
const TOP := ["neck_01", "neck_02", "head", "jaw", "eye_l", "eye_r"]
const UPPER := ["spine_02", "spine_03", "neck_01", "neck_02", "head", "jaw", "eye_l", "eye_r"]
## the end of a walk_to() or turn_to()
signal arrived
## a foot has come down, for the sound of it
signal step(at: Vector3)
static var moves: AnimationLibrary
static var info: Dictionary
static var mats: Dictionary

var kind := ""
var detail := 2
var model: Node3D
var sk: Skeleton3D
var bones: Bones
var anim: AnimationPlayer
var tree: AnimationTree
var sm: AnimationNodeStateMachinePlayback
var meshes: Array[MeshInstance3D] = []
var faces: Array = []            # [mesh, {shape name: index}]
var mood := {}                   # shape -> amount asked for
var vel := Vector3.ZERO
var pace := Vector2.ZERO
var facing := 0.0
var placed := false
var seated := false
var low := false
var lit := 0.0
var lit_to := 0.0
var pose_name := ""
var pose_w := 0.0
var pose_to := 0.0
var doing := ""
var doing_t := 0.0
var doing_full := false
var stay := false                # keeps an action at its holding point until release()
var blink_t := 2.0
var blink := 0.0
var auto := true                 # nobody calls drive(): work out the walk from where the node goes
var was := Vector3.INF
var walk := {}                   # where walk_to() is going
var caps: Array[MeshInstance3D] = []
var rng := RandomNumberGenerator.new()

# ---------------------------------------------------------------- making
## kind: a name in CAST, or a Dictionary of the same form. detail: 2 near and close up, 1 in the room, 0 one of many
func build(k: Variant, d := 2) -> Person:
	var c: Dictionary = (CAST[k] if CAST.has(k) else CAST.guard) if k is String else k; kind = k if k is String else "own"; detail = d; rng.randomize()
	if not k is String and c.get("wear") == "coat" and not c.has("apron"): c = c.duplicate(); c["wear"] = "lab"; c["suit"] = c.get("shirt", "#e6e8e4") # a plain coat: without the tabard
	model = (load(DIR + "head_%s.glb" % c.head) as PackedScene).instantiate(); add_child(model); sk = model.find_children("*", "Skeleton3D", true, false)[0]
	for f: String in [c.wear] + (["cap_" + c.head] if c.get("cap", false) else []):
		var g: PackedScene = load(DIR + "wear_%s.glb" % f); if g == null: g = load(DIR + "wear_suit.glb") # better a suit than nobody
		var w: Node = g.instantiate()
		for mi: MeshInstance3D in w.find_children("*", "MeshInstance3D", true, false): mi.owner = null; mi.get_parent().remove_child(mi); sk.add_child(mi); mi.skeleton = NodePath(".."); if f.begins_with("cap"): caps.append(mi)
		w.free()
	model.scale = Vector3.ONE * float(c.get("size", 1.0))
	for mi: MeshInstance3D in sk.find_children("*", "MeshInstance3D", true, false):
		meshes.append(mi); mi.extra_cull_margin = 0.3
		if d == 0 and mi.name in ["Lashes", "Cornea", "Teeth"]: mi.visible = false; continue
		if d == 0: mi.lod_bias = 0.35
		for i in mi.mesh.get_surface_count(): mi.set_surface_override_material(i, mat(mi.mesh.surface_get_material(i).resource_name, c, d))
		if mi.mesh.get_blend_shape_count() > 0:
			var n := {}
			for i in mi.mesh.get_blend_shape_count(): n[String(mi.mesh.get_blend_shape_name(i))] = i
			faces.append([mi, n])
	_animate(c); if c.has("child"): sk.set_bone_pose_scale(sk.find_bone("head"), Vector3.ONE * float(c.child)); sk.set_bone_pose_scale(sk.find_bone("jaw"), Vector3(0.90, 0.84, 0.88)) # a small chin
	bones = Bones.new(); bones.who = self; bones.far = d == 0; sk.add_child(bones); bones.setup(sk); layers(1); return self

## what the cameras of the game see it as: 1 everybody, 2 only cameras and mirrors, 4 only the monitor
func layers(mask: int) -> void:
	for m in meshes: Mats.relayer(m, mask)

## the same person in other colours: clothes times tint, as the old models did it
static func tinted(k: String, tint: Color, sc := 1.0) -> Dictionary:
	var c: Dictionary = CAST[k].duplicate(); c["size"] = float(c.get("size", 1.0)) * sc
	for q in ["shirt", "suit", "legs"]: if c.has(q): var o := Color(String(c[q])); c[q] = "#" + Color(minf(o.r * tint.r, 1), minf(o.g * tint.g, 1), minf(o.b * tint.b, 1)).to_html(false)
	return c
## one of many: number i always gives the same person
static func one_of(i: int) -> String: return ["guard", "inspector", "guest_1", "auditor", "relief", "guest_2", "guest_3", "founder", "guard_1974", "cleaner", "guest_4", "guard_1961", "other"][i % 13]
static func tex(n: String) -> Texture2D: return load(DIR + n) if ResourceLoader.exists(DIR + n) else null
static func mat(n: String, c: Dictionary, d: int) -> Material:
	var h: String = c.head; var key := "%s|%s|%s|%s|%d|%d" % [n, h, c.get("suit", c.get("shirt", "")), c.get("legs", ""), mini(d, 1), int(c.get("tape", -1)) if n == "p_black" else int(c.has("child"))]
	if mats.has(key): return mats[key]
	var m: Material; var wet: float = c.get("wet", 0.0)
	match n:
		"p_skin":
			var s := StandardMaterial3D.new(); s.albedo_texture = tex("skin_%s_col.jpg" % h); s.normal_enabled = true; s.normal_texture = tex("skin_%s_nrm.jpg" % h); s.normal_scale = 0.75; s.roughness_texture = tex("skin_%s_orm.jpg" % h); s.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_GREEN; s.roughness = 1.0
			s.ao_enabled = true; s.ao_texture = tex("skin_%s_orm.jpg" % h); s.ao_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_RED; s.ao_light_affect = 0.2; s.metallic_specular = 0.42
			if d > 0: s.subsurf_scatter_enabled = true; s.subsurf_scatter_strength = 0.12; s.subsurf_scatter_skin_mode = true
			if h == "t": s.albedo_color = Color(0.62, 0.66, 0.68)
			m = s
		"p_eye":
			var s := StandardMaterial3D.new(); s.albedo_texture = tex("eye_%s.png" % LOOK[h][2]); s.roughness = 0.35; s.metallic_specular = 0.4; s.albedo_color = Color(0.56, 0.55, 0.54) if h != "t" else Color(0.5, 0.52, 0.52); m = s
		"p_cornea":
			var s := StandardMaterial3D.new(); s.albedo_color = Color(0, 0, 0, 1); s.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; s.blend_mode = BaseMaterial3D.BLEND_MODE_ADD; s.disable_fog = true; s.roughness = 0.06; s.metallic_specular = 0.5; s.render_priority = 1; m = s
		"p_lash":
			var s := StandardMaterial3D.new(); s.albedo_color = Color("#120d0a"); s.albedo_texture = tex("lash.png"); s.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; s.cull_mode = BaseMaterial3D.CULL_DISABLED; s.roughness = 0.8; s.metallic_specular = 0.1; m = s
		"p_teeth":
			var s := StandardMaterial3D.new(); s.albedo_color = Color("#6b6150"); s.roughness = 0.8; s.metallic_specular = 0.1; m = s
		"p_hair", "p_curl":
			var s := ShaderMaterial.new(); s.shader = load(DIR + ("hair" if n == "p_hair" else "curl") + ".gdshader"); s.set_shader_parameter("tint", Color(LOOK[h][0])); s.set_shader_parameter("grey", LOOK[h][1]); s.set_shader_parameter("strand_tex" if n == "p_hair" else "curl_tex", tex("hair_col.png" if n == "p_hair" else "curl_col.png"))
			if n == "p_hair": s.set_shader_parameter("wet", wet)
			m = s
		_:
			var s := ShaderMaterial.new(); s.shader = load(DIR + "cloth.gdshader"); var sheet: String = {"p_shirt": "top", "p_trouser": "legs", "p_black": "legs", "p_suit": "suit", "p_linen": "suit", "p_coat": "coat"}.get(n, "legs")
			for q in ["col", "nrm", "orm"]: s.set_shader_parameter(q + "_tex", tex("%s_%s.jpg" % [sheet, q]))
			s.set_shader_parameter("tint", Color({"p_shirt": c.get("shirt", "#dcdcd8"), "p_trouser": c.get("legs", "#1d222d"), "p_suit": c.get("suit", "#222222"), "p_coat": c.get("shirt", "#7d95a8"), "p_apron": c.get("apron", "#3f6b78")}.get(n, "#ffffff"))); s.set_shader_parameter("wet", wet)
			if n == "p_linen": s.set_shader_parameter("plain", c.has("child"))
			if n == "p_black": s.set_shader_parameter("weave", 0.0); s.set_shader_parameter("tape_tex", tex("tapes.png")); s.set_shader_parameter("tape", float(c.get("tape", -1)))
			m = s
	mats[key] = m; return m

func _animate(c: Dictionary) -> void:
	if moves == null:
		var s: Node = (load(DIR + "moves.glb") as PackedScene).instantiate(); var p: AnimationPlayer = s.find_children("*", "AnimationPlayer", true, false)[0]; moves = p.get_animation_library(p.get_animation_library_list()[0]).duplicate(); s.free()
		info = (load(DIR + "moves.json") as JSON).data
		for n in moves.get_animation_list():
			if info.has(String(n)): moves.get_animation(n).loop_mode = Animation.LOOP_LINEAR if info[String(n)].loop else Animation.LOOP_NONE
	anim = AnimationPlayer.new(); anim.name = "Anim"; model.add_child(anim); anim.root_node = NodePath(".."); anim.add_animation_library("", moves); anim.active = false
	if c.head == "t": sk.motion_scale = sk.get_bone_rest(sk.find_bone("hips")).origin.y / 0.904
	var b := AnimationNodeBlendTree.new(); var s := AnimationNodeStateMachine.new()
	s.add_node("loco", _space(LOCO, "still" if c.get("still", false) else "idle")); s.add_node("low", _space(LOW, "crouch")); s.add_node("sit_down", _clip("sit_down")); s.add_node("sit", _clip("sit")); s.add_node("stand_up", _clip("stand_up"))
	for t: Array in [["Start", "loco", 0.0, true], ["loco", "low", 0.35, false], ["low", "loco", 0.35, false], ["loco", "sit_down", 0.2, false], ["sit_down", "sit", 0.25, true], ["sit", "stand_up", 0.2, false], ["stand_up", "loco", 0.3, true], ["loco", "sit", 0.0, false]]:
		var q := AnimationNodeStateMachineTransition.new(); q.xfade_time = t[2]; q.switch_mode = AnimationNodeStateMachineTransition.SWITCH_MODE_AT_END if t[3] and t[0] != "Start" else AnimationNodeStateMachineTransition.SWITCH_MODE_IMMEDIATE; q.advance_mode = AnimationNodeStateMachineTransition.ADVANCE_MODE_AUTO if t[3] else AnimationNodeStateMachineTransition.ADVANCE_MODE_ENABLED
		if t[1] == "sit" and t[0] == "loco": q.priority = 9
		s.add_transition(t[0], t[1], q)
	b.add_node("base", s); b.add_node("pace", AnimationNodeTimeScale.new()); b.connect_node("pace", 0, "base")
	b.add_node("pose_clip", _clip("read")); b.add_node("pose", _mask(AnimationNodeBlend2.new(), "upper")); b.connect_node("pose", 0, "pace"); b.connect_node("pose", 1, "pose_clip")
	b.add_node("torch_clip", _clip("torch")); b.add_node("torch", _mask(AnimationNodeBlend2.new(), "arm_r")); b.connect_node("torch", 0, "pose"); b.connect_node("torch", 1, "torch_clip")
	for q in ["upper", "head", "full"]:
		b.add_node(q + "_clip", _clip("press_desk")); b.add_node(q + "_seek", AnimationNodeTimeScale.new()); b.connect_node(q + "_seek", 0, q + "_clip"); var o := AnimationNodeOneShot.new(); o.fadein_time = 0.16; o.fadeout_time = 0.28; b.add_node(q, o if q == "full" else _mask(o, q)); b.connect_node(q, 0, {"upper": "torch", "head": "upper", "full": "head"}[q]); b.connect_node(q, 1, q + "_seek")
	b.connect_node("output", 0, "full"); tree = AnimationTree.new(); tree.name = "Tree"; tree.tree_root = b; model.add_child(tree); tree.anim_player = NodePath("../Anim"); tree.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL; tree.active = true; sm = tree.get("parameters/base/playback"); tree.set("parameters/pace/scale", 1.0); tree.advance(rng.randf() * 0.01)

static func _clip(n: String) -> AnimationNodeAnimation: var a := AnimationNodeAnimation.new(); a.animation = n; return a
static func _space(L: Dictionary, idle: String) -> AnimationNodeBlendSpace2D:
	var s := AnimationNodeBlendSpace2D.new(); s.sync = true; s.min_space = Vector2(-1.5, -1.5); s.max_space = Vector2(1.5, 3); s.auto_triangles = true
	for n: String in L: s.add_blend_point(_clip(idle if L[n] == Vector2.ZERO else n), L[n], -1, n)
	if L.size() < 4: s.add_blend_point(_clip("crouch_walk"), Vector2(0.6, 0.1), -1, "left"); s.add_blend_point(_clip("crouch_walk"), Vector2(-0.6, 0.1), -1, "right")
	return s
func _mask(n: AnimationNode, part: String) -> AnimationNode:
	n.filter_enabled = true; var base := String(model.get_path_to(sk)) + ":"
	for i in sk.get_bone_count():
		var b := sk.get_bone_name(i); var arm := b.ends_with("_r") and not (b.begins_with("thigh") or b.begins_with("calf") or b.begins_with("foot") or b.begins_with("ball") or b.begins_with("knee") or b.begins_with("eye")); var arml := arm or (b.ends_with("_l") and not (b.begins_with("thigh") or b.begins_with("calf") or b.begins_with("foot") or b.begins_with("ball") or b.begins_with("knee")))
		if (part == "arm_r" and arm) or (part == "head" and b in TOP) or (part == "upper" and (arml or b in UPPER)): n.set_filter_path(NodePath(base + b), true)
	return n

# ---------------------------------------------------------------- moving
## velocity in the world, yaw (0 faces +Z) and pitch (up is positive) of the view, seconds
func drive(velocity: Vector3, yaw: float, pitch: float, dt: float) -> void:
	auto = false
	if not placed: facing = yaw; placed = true
	var sp := Vector2(velocity.x, velocity.z).length(); vel = vel.lerp(velocity, 1.0 - exp(-dt * 9.0)); if sp < 0.02 and vel.length() < 0.04: vel = Vector3.ZERO
	# the body follows the view at once when it walks, and lags behind it when it stands
	var off := wrapf(yaw - facing, -PI, PI); var lag := 0.0 if sp > 0.15 or seated else 0.45
	if seated: pass
	elif absf(off) > lag: facing += (off - signf(off) * lag) * (1.0 - exp(-dt * (10.0 if sp > 0.15 else 6.0)))
	rotation.y = facing; off = wrapf(yaw - facing, -PI, PI); bones.turn = clampf(off, -1.2, 1.2); bones.nod = clampf(-pitch, -1.0, 1.0); _go(dt)
## Walks to a point of the world on their own feet: turns to it, goes, slows down, turns to `end` (a yaw; INF: stays as they came) and then says `arrived`.
##   await p.walk_to(Vector3(0.2, 0, -1.4), 1.2, PI)
## how: "" as people do (a step to the side when it is less than half a metre), "back" backwards, "keep" without turning. seconds: be there in this time, whatever the speed
func walk_to(target: Vector3, speed := 1.2, end := INF, how := "", seconds := 0.0) -> Signal:
	if sk == null: return arrived
	var d := target - global_position; var far := Vector2(d.x, d.z).length(); auto = true; sit(false)
	if how == "" and far < 0.45: how = "keep"; speed = minf(speed, 0.5)
	if seconds > 0.0:
		var yaw := global_rotation.y; var t := seconds; var to := atan2(d.x, d.z)
		if how != "keep": t -= maxf(absf(wrapf(to + (PI if how == "back" else 0.0) - yaw, -PI, PI)) - 0.8, 0.0) / 2.4; yaw = to
		if end < INF: t -= maxf(absf(wrapf(end - yaw, -PI, PI)) - 0.3, 0.0) / 2.4 + 0.2
		t = maxf(t, 0.4); speed = clampf((t - sqrt(maxf(t * t - 2.45 * far, 0.0))) / 1.225, 0.25, 2.7)
	walk = {"to": target, "via": [], "v": minf(Vector2(vel.x, vel.z).length(), speed), "w": 0.0, "speed": speed, "end": end, "how": how, "all": maxf(far, 0.001), "y": global_position.y}; return arrived
## the same past several points, without a stop between them: await p.walk_along([Vector3(-1.5, 0, 1.2), Vector3(0.1, 0, 1.0)], 1.1, PI / 2)
func walk_along(points: Array, speed := 1.2, end := INF) -> Signal:
	var all := 0.0; var at := global_position
	for q: Vector3 in points: all += at.distance_to(q); at = q
	walk_to(points[0], speed, end); walk.how = ""; walk.via = points.slice(1); walk.to = points[0]; walk.last = points[-1]; walk.all = maxf(all, 0.001); return arrived
## turns on the spot, to a yaw or towards a point of the world
func turn_to(to: Variant) -> Signal: return walk_to(global_position, 1.0, atan2(to.x - global_position.x, to.z - global_position.z) if to is Vector3 else float(to), "keep")
func halt() -> void:
	if walk: walk = {}; bones.turn = 0.0; arrived.emit()
func _stroll(dt: float) -> void:
	if walk.is_empty() or dt <= 0.0: return
	if is_visible_in_tree() and String(sm.get_current_node()) in ["sit", "sit_down", "stand_up"]: return
	var d: Vector3 = walk.to - global_position; d.y = 0.0; var near := d.length()
	if walk.via and near < 0.35: walk.to = walk.via.pop_front(); d = walk.to - global_position; d.y = 0.0; near = d.length()
	var left := near; var at: Vector3 = walk.to
	for q: Vector3 in walk.via: left += at.distance_to(q); at = q
	var yaw := global_rotation.y; var want := yaw; var way := atan2(d.x, d.z)
	if left > 0.25 and walk.how != "keep": want = way + (PI if walk.how == "back" else 0.0)
	elif float(walk.end) < INF: want = walk.end
	var off := wrapf(want - yaw, -PI, PI); var top: float = float(walk.speed) * (1.0 - smoothstep(0.5, 1.2, absf(off))) if left > 0.25 else float(walk.speed)
	walk.v = move_toward(walk.v, minf(top, sqrt(2.6 * left) + 0.03), dt * 2.2); walk.w = move_toward(walk.w, clampf(off * 4.5, -2.6, 2.6), dt * 12.0); rotation.y += float(walk.w) * dt; bones.turn = clampf(off, -1.1, 1.1)
	var go := minf(float(walk.v) * dt, near); left -= go
	if walk.how == "" and left > 0.3: way = lerp_angle(way, yaw, 0.65 * smoothstep(0.3, 0.8, near)) # round the corner, not across it
	var p := global_position + Vector3(sin(way), 0, cos(way)) * go; p.y = lerpf((walk.get("last", walk.to) as Vector3).y, walk.y, clampf(left / float(walk.all), 0.0, 1.0)); global_position = p
	if left < 0.004 and absf(off) < 0.02: walk = {}; bones.turn = 0.0; arrived.emit()
func _process(dt: float) -> void:
	_stroll(dt)
	if not auto or sk == null or not is_visible_in_tree(): was = Vector3.INF; return
	var p := global_position; var v := (p - was) / maxf(dt, 0.001) if was.is_finite() else Vector3.ZERO; was = p; v.y = 0.0
	if v.length() > 6.0: v = Vector3.ZERO; vel = v; bones.forget()
	vel = vel.lerp(v, 1.0 - exp(-dt * 7.0)); if v == Vector3.ZERO and vel.length() < 0.04: vel = v
	facing = global_rotation.y; placed = true; _go(dt)
func _go(dt: float) -> void:
	var s: float = model.scale.x * sk.motion_scale * scale.x; var l := vel.rotated(Vector3.UP, -facing) / s; var v := Vector2(l.x, l.z); var a := v.length(); var c := 1.0
	if a > 0.02:
		# slow steps are both shorter and slower; past the fastest clip the legs only go faster
		var top := 2.543 if v.y > 0.3 * a else 0.765 if v.y < -0.3 * a else 0.55
		c = clampf(0.55 + 0.45 * a / 1.0, 0.55, 1.0) if a < 1.0 else clampf(a / 1.267, 1.0, 1.18) if a < 1.7 else lerpf(1.18, 1.0, clampf((a - 1.7) / 0.6, 0, 1))
		if a / c > top: c = a / top
	pace = v / c; tree.set("parameters/base/loco/blend_position", pace); tree.set("parameters/base/low/blend_position", pace); tree.set("parameters/pace/scale", c); bones.speed = a; tick(dt)

## for people who are not driven: call it once a frame instead of drive()
func tick(dt: float) -> void:
	lit = move_toward(lit, lit_to, dt * 4.0); tree.set("parameters/torch/blend_amount", smoothstep(0.0, 1.0, lit)); pose_w = move_toward(pose_w, pose_to, dt * 3.2); tree.set("parameters/pose/blend_amount", smoothstep(0.0, 1.0, pose_w))
	if doing:
		doing_t += dt * float(tree.get("parameters/%s_seek/scale" % ("full" if doing_full else "upper"))); var i: Dictionary = info[doing]
		if stay and i.has("hold") and doing_t >= i.hold[0]: tree.set("parameters/%s_seek/scale" % ("full" if doing_full else "upper"), 0.0)
		if doing == "cap_off" and caps and doing_t >= float(i.contact): cap_to_hand()
		if doing_t >= float(i.dur) - 0.02: doing = ""; bones.reach.clear()
	_face(dt); bones.dt += dt; tree.advance(dt)

## plays something once. target: the thing in the world that the hand should meet. Returns the seconds until contact
func act(n: String, target := Vector3.INF, keep := false) -> float:
	if not info.has(n): push_warning("no movement " + n); return 0.0
	var i: Dictionary = info[n]
	if i.layer == "head": ((tree.tree_root as AnimationNodeBlendTree).get_node("head_clip") as AnimationNodeAnimation).animation = n; tree.set("parameters/head_seek/scale", 1.0); tree.set("parameters/head/request", AnimationNodeOneShot.ONE_SHOT_REQUEST_FIRE); return float(i.dur) * 0.4
	if i.get("pose", false) and i.layer == "full": loop(n); return 0.3
	if i.get("pose", false) or (i.loop and i.layer == "upper"): pose(n); return 0.3
	if i.loop: return 0.0
	doing_full = i.layer == "full" and not seated; var q := "full" if doing_full else "upper"; ((tree.tree_root as AnimationNodeBlendTree).get_node(q + "_clip") as AnimationNodeAnimation).animation = n; tree.set("parameters/%s_seek/scale" % q, 1.0); tree.set("parameters/%s/request" % q, AnimationNodeOneShot.ONE_SHOT_REQUEST_FIRE); doing = n; doing_t = 0.0; stay = keep; bones.reach.clear()
	var to := String(i.get("to", ""))
	if to in ["inspect", "phone", "cap_held"]: pose(to, float(i.dur) - 0.3)
	elif n in ["put_down"]: pose("")
	if target.is_finite() and i.has("touch"):
		for h: String in i.touch: bones.reach[h] = {"goal": target, "touch": Vector3(i.touch[h][0], i.touch[h][1], i.touch[h][2]), "in": float(i.get("contact", i.get("hold", [0.4])[0])), "out": float(i.get("release", i.get("hold", [0, 0.6])[-1]))}
	return float(i.get("contact", i.get("hold", [i.dur])[0]))
## lets go of an action that was kept (lean, peephole)
func release() -> void: stay = false; tree.set("parameters/full_seek/scale", 1.0); tree.set("parameters/upper_seek/scale", 1.0)
## a posture of the arms that stays: read, write, phone, inspect, drink, talk, "" for none
func pose(n: String, after := 0.0) -> void:
	if after > 0.0: await get_tree().create_timer(after).timeout
	if n: ((tree.tree_root as AnimationNodeBlendTree).get_node("pose_clip") as AnimationNodeAnimation).animation = n
	if n and pose_to == 0.0 and after > 0.0: pose_w = 0.6
	pose_name = n; pose_to = 1.0 if n else 0.0
## a loop for the whole body that is not walking: wheel, wheel_hold, climb, tiptoe, breathless, "" to stop. pace: how fast it goes
func loop(n: String, pace_ := 1.0) -> void:
	if n: doing = ""; doing_full = true; ((tree.tree_root as AnimationNodeBlendTree).get_node("full_clip") as AnimationNodeAnimation).animation = n; tree.set("parameters/full_seek/scale", pace_); tree.set("parameters/full/request", AnimationNodeOneShot.ONE_SHOT_REQUEST_FIRE)
	else: tree.set("parameters/full/request", AnimationNodeOneShot.ONE_SHOT_REQUEST_FADE_OUT)
## hands stay on two points of the world for as long as wanted (INF lets go). Shoulder, chest, hips and knees go along, the other arm balances.
## fingers, back: where the fingers point and the back of the hand looks, in the world. Without them an empty hand follows its forearm, a hand that holds something stays as it is.
func hand_to(hand: String, p: Vector3, fingers := Vector3.INF, back := Vector3.INF) -> void:
	if p.is_finite(): bones.pin[hand] = p
	else: bones.pin.erase(hand)
	if p.is_finite() and fingers.is_finite(): bones.aim[hand] = [fingers, back if back.is_finite() else Vector3.UP]
	elif p.is_finite(): bones.aim.erase(hand)
## how far the fingers are closed: 0 flat, 0.35 about a plate, 0.6 round a mug, 1 a fist; -1: as the movement has them. Goes there softly
func curl(hand: String, amount: float) -> void: bones.curl_to[hand] = amount
## puts a thing in a hand: its -Z points out over the forefinger side, its +Y out of the back of the hand
func hold(node: Node3D, hand := "r") -> void:
	var a := BoneAttachment3D.new(); a.bone_name = "grip_" + hand; sk.add_child(a); var old := node.get_parent()
	if old: old.remove_child(node)
	if old is BoneAttachment3D and old.get_child_count() == 0: old.queue_free()
	a.add_child(node); node.transform = bones.grip(hand)
## hats, badges, moustaches: a child of this person, standing where it should be when they stand straight, moves with that bone from now on
func pin_to(node: Node3D, bone := "head") -> void:
	var t := node.transform; var a := BoneAttachment3D.new(); a.bone_name = bone; sk.add_child(a); node.get_parent().remove_child(node); a.add_child(node)
	var k := sk.global_transform.affine_inverse() * global_transform; node.transform = Transform3D(Basis(), -sk.get_bone_global_rest(sk.find_bone(bone)).origin) * k * t
## the peaked cap goes from the head into a hand, exactly from where it is (act("cap_off") does it at the right moment)
func cap_to_hand(hand := "r") -> void:
	var h := sk.find_bone("head"); var g := sk.global_transform; var on: Transform3D = g * sk.get_bone_global_pose(h) if bones.done.is_empty() else bones.done[h]; var i := sk.find_bone("hand_" + hand); var at: Transform3D = g * sk.get_bone_global_pose(i) if bones.done.is_empty() else bones.done[i]
	for m in caps: var a := BoneAttachment3D.new(); a.bone_name = "hand_" + hand; sk.add_child(a); m.skeleton = NodePath(""); m.skin = null; m.get_parent().remove_child(m); a.add_child(m); m.transform = at.affine_inverse() * on * sk.get_bone_global_rest(h).affine_inverse()
	caps.clear()
## how high the top of the head is, standing straight
func crown() -> float:
	var y := 0.0; for m in meshes: if m.name.begins_with("Skin") or m.name.begins_with("Head"): y = maxf(y, m.mesh.get_aabb().end.y)
	return (y if y > 0.5 else 1.70) * model.scale.y
## a hat, a helmet: the node's own middle comes `sink` below the top of the head, over the middle of the skull (5 cm before the body's axis), and stays with it.
## Made for a grown-up's head; smaller people get it smaller
func put_on(node: Node3D, sink := 0.03) -> void:
	if node.get_parent() and node.get_parent() != self: node.get_parent().remove_child(node)
	if node.get_parent() == null: add_child(node)
	var s := model.scale.y; node.position = Vector3(node.position.x * s, crown() - sink * s, (node.position.z + 0.05) * s); node.scale *= s; pin_to(node, "head")
## stands still for ever, as a picture or a figure does: no breath, no blink, no work for the computer
func freeze() -> void: auto = false; halt(); tick(0.0)
## of stone, of wax, of anything: every part gets the material, the hair keeps its shape and takes the colour
func carve(m: Material, hair: Color) -> void:
	for x in meshes:
		if x.name in ["Lashes", "Cornea"]: x.visible = false; continue
		for i in x.mesh.get_surface_count():
			var o := x.get_surface_override_material(i)
			if o is ShaderMaterial and x.name.begins_with("Hair"): var h: ShaderMaterial = o.duplicate(); h.set_shader_parameter("tint", hair); h.set_shader_parameter("grey", 0.0); x.set_surface_override_material(i, h)
			else: x.set_surface_override_material(i, m)
	freeze()
## bent forward from the waist with the face up, 0..1: how the tall one looks down at people
func stoop(amount: float) -> void: bones.stoop = amount
func torch(on: bool) -> void: lit_to = 1.0 if on else 0.0
func sit(on: bool, at_once := false) -> void:
	if on == seated: return
	seated = on; low = false
	if at_once: sm.start("sit" if on else "loco")
	else: sm.travel("sit_down" if on else "loco") # which goes on to "sit" by itself
func crouch(on: bool) -> void:
	if on == low or seated: return
	low = on; sm.travel("low" if on else "loco")
## head and eyes follow a point; INF looks ahead again
func look_at_point(p: Vector3) -> void: bones.look = p
## blink smile sad fear angry purse wide squint, 0..1
func express(n: String, amount: float) -> void: mood[n] = clampf(amount, 0.0, 1.0)
## after a jump to another place: forget where the feet were
func place(p: Vector3, yaw: float) -> void: global_position = p; facing = yaw; rotation.y = yaw; placed = true; vel = Vector3.ZERO; walk = {}; bones.done.clear(); bones.forget()
## where a bone was drawn last, in the world: head, hand_r, grip_r (the middle of the grip), index_03_r, foot_l, ball_l ...
func bone_at(n: String) -> Vector3: var i := sk.find_bone(n); return (sk.global_transform * sk.get_bone_global_pose(i)).origin if bones.done.is_empty() else (bones.done[i] as Transform3D).origin
func _face(dt: float) -> void:
	blink_t -= dt
	if blink_t < 0.0: blink_t = 99.0 if kind == "figure" else rng.randf_range(1.6, 5.5) if rng.randf() > 0.15 else 0.28; blink = 1.0
	blink = maxf(blink - dt / 0.19, 0.0); var b := 1.0 - absf(blink * 2.0 - 1.0) if blink > 0.0 else 0.0
	for f: Array in faces:
		for n: String in f[1]: var v: float = mood.get(n, 0.0); f[0].set_blend_shape_value(f[1][n], maxf(v, smoothstep(0.0, 0.8, b)) if n == "blink" else v)

# ---------------------------------------------------------------- what the clips cannot know: ground, targets, twist
class Limb:
	var a: int; var b: int; var c: int; var la: float; var lb: float; var u0: Basis; var f0: Basis
	func _init(s: Skeleton3D, rest: Array, x: String, y: String, z: String, pole := Vector3.ZERO) -> void:
		a = s.find_bone(x); b = s.find_bone(y); c = s.find_bone(z); var u: Vector3 = rest[b] - rest[a]; var f: Vector3 = rest[c] - rest[b]; la = u.length(); lb = f.length(); u /= la; f /= lb; var n := u.cross(f) if pole == Vector3.ZERO else pole.cross(u); var nu := (n - u * n.dot(u)).normalized(); var nf := (n - f * n.dot(f)).normalized(); u0 = Basis(u, nu, u.cross(nu)).transposed(); f0 = Basis(f, nf, f.cross(nf)).transposed()
class Bones extends SkeletonModifier3D:
	var who: Person; var far := false; var s: Skeleton3D; var ix := {}; var rest := []; var leg := {}; var arm := {}
	var dt := 0.0; var speed := 0.0; var turn := 0.0; var nod := 0.0; var stoop := 0.0; var look := Vector3.INF; var ly := 0.0; var lp := 0.0; var ey := 0.0; var ep := 0.0
	var reach := {}; var pin := {}; var pin_w := {"l": 0.0, "r": 0.0}; var pin_p := {"l": Vector3.ZERO, "r": Vector3.ZERO}; var foot := {}; var stand := {}; var aim := {}; var aim_w := {"l": 0.0, "r": 0.0}; var aim_b := {"l": Basis(), "r": Basis()}; var fol := {}; var follow := 1.0; var curl_to := {}; var curl_now := {}; var curl_w := {"l": 0.0, "r": 0.0}; var drop := 0.0; var palm := {}; var clock := 0.0; var done: Array[Transform3D] = []
	func setup(k: Skeleton3D) -> void:
		s = k; rest.resize(s.get_bone_count())
		for i in s.get_bone_count(): ix[String(s.get_bone_name(i))] = i; rest[i] = s.get_bone_global_rest(i).origin
		for h: String in ["l", "r"]:
			leg[h] = Limb.new(s, rest, "thigh_" + h, "calf_" + h, "foot_" + h, Vector3(0.12 if h == "l" else -0.12, 0, 1)); arm[h] = Limb.new(s, rest, "upperarm_" + h, "lowerarm_" + h, "hand_" + h)
			var d: Vector3 = (rest[ix["middle_01_" + h]] - rest[ix["hand_" + h]]).normalized(); var t: Vector3 = rest[ix["index_01_" + h]] - rest[ix["pinky_01_" + h]]; t = (t - d * t.dot(d)).normalized(); palm[h] = [d, t]
		forget()
	func forget() -> void:
		for h: String in ["l", "r"]: foot[h] = {"on": false, "p": Vector3.ZERO, "b": Basis(), "was": Vector3.INF, "off": Vector3.ZERO, "bo": 0.0, "step": -1.0, "from": Vector3.ZERO, "fb": Basis()}
	func grip(h: String) -> Transform3D: var z: Vector3 = -palm[h][1]; var y: Vector3 = (palm[h][0] as Vector3).cross(palm[h][1] as Vector3) * (-1.0 if h == "l" else 1.0); return Transform3D(Basis(y.cross(z), y, z).orthonormalized(), Vector3.ZERO)
	func world_turn(i: int, r: Basis) -> void:
		var p := s.get_bone_parent(i); var pb := s.get_bone_global_pose(p).basis if p >= 0 else Basis(); s.set_bone_pose_rotation(i, (pb.inverse() * r).orthonormalized().get_rotation_quaternion())
	func add_turn(i: int, r: Basis) -> void: world_turn(i, r * s.get_bone_global_pose(i).basis)
	func solve(l: Limb, t: Vector3, pole: Vector3, end: Basis) -> void:
		var o := s.get_bone_global_pose(l.a).origin; var d := t - o; var L := clampf(d.length(), absf(l.la - l.lb) + 0.02, (l.la + l.lb) * 0.9985); d = d.normalized(); var x := (l.la * l.la - l.lb * l.lb + L * L) / (2.0 * L); var h := sqrt(maxf(l.la * l.la - x * x, 0.0)); var p := (pole - d * pole.dot(d)).normalized(); var k := o + d * x + p * h; var e := o + d * L; var u := (k - o).normalized(); var f := (e - k).normalized(); var n := p.cross(d).normalized(); var ub := Basis(u, n, u.cross(n)) * l.u0; var fb := Basis(f, n, f.cross(n)) * l.f0; world_turn(l.a, ub); world_turn(l.b, fb); world_turn(l.c, end)
	static func twist(q: Quaternion, ax: Vector3) -> float: return wrapf(2.0 * atan2(q.x * ax.x + q.y * ax.y + q.z * ax.z, q.w), -PI, PI)
	static func soft(a: float, b: float, r: float) -> float: return lerpf(a, b, 1.0 - exp(-r))
	func _process_modification() -> void:
		var d := minf(dt, 0.1); dt = 0.0; clock += d
		if who == null: return
		if stoop > 0.001:
			for q: Array in [["spine_01", 0.26], ["spine_02", 0.24], ["spine_03", 0.20], ["neck_01", -0.14], ["neck_02", -0.18], ["head", -0.26]]: add_turn(ix[q[0]], Basis(Vector3.RIGHT, stoop * q[1]))
		if not far:
			for h: String in ["l", "r"]: stand[h] = s.get_bone_global_pose((leg[h] as Limb).c) # where the feet are before the rest of somebody bends
			_body(d)
		_head(d)
		if not far: _legs(d); _arms(d); _fingers(d)
		_helpers(); var g := s.global_transform; done.resize(rest.size() if not far else 0)
		for i in done.size(): done[i] = g * s.get_bone_global_pose(i)
	## What the rest of somebody does while a hand is on its way: nobody reaches with an arm alone
	func _body(d: float) -> void:
		var gi := s.global_transform.affine_inverse(); var yaw := 0.0; var lean := Vector3.ZERO; var hip := Vector3.ZERO; var sh := {}; var free := {}; var still := speed < 0.15 and not who.seated and not (who.doing_full and who.doing)
		for h: String in ["l", "r"]:
			var l: Limb = arm[h]; var S := s.get_bone_global_pose(l.a).origin; var side := 1.0 if h == "l" else -1.0; var L := l.la + l.lb; var c := s.get_bone_global_pose(l.c).origin
			var w := smoothstep(0.0, 1.0, float(pin_w[h])) if pin.has(h) or float(pin_w[h]) > 0.0 else 0.0
			var to: Vector3 = (gi * (pin.get(h, pin_p[h]) as Vector3) - S).lerp(c - S, 1.0 - w) if w > 0.0 else c - S
			if not fol.has(h): fol[h] = [c - S, Vector3.ZERO, 0.0]
			var f: Array = fol[h]; var n := maxi(1, ceili(d / 0.02)) # a soft spring: the body comes a moment after the hand and settles
			for i in n: var q := d / n; f[1] = (f[1] as Vector3) + ((to - (f[0] as Vector3)) * 60.0 - (f[1] as Vector3) * 14.0) * q; f[0] = (f[0] as Vector3) + (f[1] as Vector3) * q; f[2] = float(f[2]) + (w - float(f[2])) * minf(1.0, 7.0 * q)
			var k: float = float(f[2]) * follow; free[h] = 1.0 - k
			if k < 0.002: continue
			var v: Vector3 = f[0]; var flat := Vector3(v.x, 0, v.z); var hz := flat.length() / L; var e := v.length() / L; var ext := smoothstep(0.30, 1.0, hz); var dir := flat.normalized() if flat.length() > 0.01 else Vector3.BACK
			yaw += k * (-side) * (0.22 * ext * clampf(dir.z, -0.3, 1.0)) + k * 0.20 * clampf((v.x - side * 0.12) / L, -1.0, 1.0) * ext
			var down := clampf((-v.y / L - 0.45) * 1.3, 0.0, 1.0) * smoothstep(0.25, 0.6, hz); lean += dir * k * (1.0 - 0.9 * smoothstep(0.1, 0.7, v.y / L)) * minf(0.12 * ext + 0.35 * down + 0.8 * maxf(e - 0.94, 0.0), 0.9)
			var deep := clampf((-v.y - L * 1.02) / 0.75, 0.0, 1.0); hip += k * (Vector3(side * 0.018 * ext, 0, 0) + dir * 0.02 * ext - dir * (0.0 if who.low else 0.14) * (down * 0.5 + deep) + Vector3(0, -0.40 * deep - 0.03 * down, 0))
			sh[h] = [k * (0.30 * smoothstep(-0.25, 0.75, v.y / L) + 0.06 * ext), k * 0.24 * ext * clampf(dir.z, 0.0, 1.0)]
		if sh.is_empty(): return
		yaw = clampf(yaw, -0.45, 0.45); var la := minf(lean.length(), 0.9)
		if still: var hp := s.get_bone_pose_position(ix.hips); s.set_bone_pose_position(ix.hips, hp + hip * (0.45 if who.low else 1.0)); add_turn(ix.hips, Basis(Vector3.UP, yaw * 0.25)) # the feet stay where they stand, the knees do the rest
		var ax := Vector3.UP.cross(lean.normalized()) if la > 0.001 else Vector3.RIGHT; var ld := lean.normalized() if la > 0.001 else Vector3.BACK; la *= lerpf(0.55, 1.0, clampf(ld.z, 0.0, 1.0)) # sideways nobody bends as far
		for q: Array in [["spine_01", 0.34, 0.24], ["spine_02", 0.34, 0.33], ["spine_03", 0.32, 0.43]]: add_turn(ix[q[0]], Basis(Vector3.UP, yaw * q[2]) * Basis(ax, la * q[1]))
		for q: Array in [["neck_01", 0.25], ["neck_02", 0.25], ["head", 0.30]]: add_turn(ix[q[0]], Basis(ax, -la * q[1]) * Basis(Vector3.UP, -yaw * q[1]))
		for h: String in ["l", "r"]:
			var side := 1.0 if h == "l" else -1.0
			if sh.has(h): add_turn(ix["clavicle_" + h], Basis(Vector3.UP, -side * float(sh[h][1])) * Basis(Vector3.BACK, side * float(sh[h][0])))
			else:
				var o: Array = sh["r" if h == "l" else "l"]; var k := clampf(float(o[1]) / 0.24 + la * 0.6, 0.0, 1.0) * float(free[h]) * (0.0 if who.doing or who.pose_w > 0.1 else 1.0); if k < 0.01: continue
				add_turn(arm[h].a, Basis(Vector3.BACK, side * (0.10 + 0.10 * la) * k) * Basis(Vector3.RIGHT, (0.20 - la * 0.5) * k)); add_turn(arm[h].b, Basis(Vector3.RIGHT, -0.34 * k)) # hangs straight down when the back is bent, a little bent itself
	func _fingers(d: float) -> void:
		for h: String in ["l", "r"]:
			var on: bool = float(curl_to.get(h, -1.0)) >= 0.0; curl_w[h] = move_toward(curl_w[h], 1.0 if on else 0.0, d * 4.0); if float(curl_w[h]) <= 0.0: continue
			if on: curl_now[h] = lerpf(float(curl_now.get(h, curl_to[h])), float(curl_to[h]), 1.0 - exp(-d * 9.0))
			var c: float = float(curl_now.get(h, 0.0)) * 0.88; var k := smoothstep(0.0, 1.0, float(curl_w[h])); var sg := -1.0 if h == "l" else 1.0; var t: Vector3 = palm[h][1]; var up: Vector3 = palm[h][0]
			for q: Array in [["index", 0.92, 1.0], ["middle", 1.0, 1.05], ["ring", 1.04, 1.08], ["pinky", 1.02, 1.0]]:
				for j in 3: var i: int = ix["%s_0%d_%s" % [q[0], j + 1, h]]; var a: float = sg * c * [1.15, 1.55, 0.95][j] * q[1] + sg * [0.10, 0.14, 0.08][j]; _bend(i, t, a, k)
			for j in 3: _bend(ix["thumb_0%d_%s" % [j + 1, h]], (up * (-0.80 if j == 0 else -0.95) + t * (0.45 if j == 0 else 0.15)).normalized(), sg * c * [0.62, 0.60, 0.75][j], k) # across the palm, over the fingers
	func _bend(i: int, axis: Vector3, a: float, k: float) -> void:
		var r := s.get_bone_rest(i).basis; var ax := (s.get_bone_global_rest(i).basis.inverse() * axis).normalized(); s.set_bone_pose_rotation(i, s.get_bone_pose_rotation(i).slerp((r * Basis(ax, a)).get_rotation_quaternion(), k))
	func _head(d: float) -> void:
		var y := turn; var p := nod; var gy := 0.0; var gp := 0.0
		if look.is_finite():
			var e := s.global_transform.affine_inverse() * look - s.get_bone_global_pose(ix.head).origin - Vector3(0, 0.05, 0.05); y = clampf(atan2(e.x, e.z), -1.5, 1.5) * smoothstep(0.12, 0.5, Vector2(e.x, e.z).length() / maxf(e.length(), 0.01)); p = clampf(-atan2(e.y, Vector2(e.x, e.z).length()), -0.7, 0.9)
		gy = clampf(y - ly, -0.45, 0.45); gp = clampf(p - lp, -0.3, 0.3); var hy := clampf(y * 0.86, -1.25, 1.25); ly = soft(ly, hy, d * 5.5); lp = soft(lp, p * 0.85, d * 6.0); ey = soft(ey, gy, d * 26.0); ep = soft(ep, gp, d * 26.0)
		if absf(ly) + absf(lp) < 0.002: pass
		else:
			for q: Array in [["spine_02", 0.10, 0.06], ["spine_03", 0.14, 0.08], ["neck_01", 0.20, 0.22], ["neck_02", 0.24, 0.26], ["head", 0.32, 0.38]]: add_turn(ix[q[0]], Basis(Vector3.UP, ly * q[1]) * Basis(Basis(Vector3.UP, ly) * Vector3.RIGHT, lp * q[2]))
		# a movement that turns round and a look over the shoulder together are more than a neck can do
		var hd := _yaw(ix.head); var over := 0.0
		for q: Array in [["spine_03", 1.15], ["hips", 1.55]]: var a := wrapf(hd - _yaw(ix[q[0]]), -PI, PI); var o := a - clampf(a, -float(q[1]), float(q[1])); if absf(o) > absf(over): over = o
		if absf(over) > 0.002: for q: Array in [["neck_01", 0.3], ["neck_02", 0.3], ["head", 0.4]]: add_turn(ix[q[0]], Basis(Vector3.UP, -over * float(q[1])))
		var g := Basis.from_euler(Vector3(ep, ey, 0)); for h in ["l", "r"]: s.set_bone_pose_rotation(ix["eye_" + h], (g * Basis(s.get_bone_pose_rotation(ix["eye_" + h]))).get_rotation_quaternion())
	func _yaw(i: int) -> float: var f := (s.get_bone_global_pose(i).basis.orthonormalized() * s.get_bone_global_rest(i).basis.orthonormalized().inverse()) * Vector3.BACK; return atan2(f.x, f.z)
	func _legs(d: float) -> void:
		var g := s.global_transform; var gi := g.affine_inverse(); var k := g.basis.get_scale().y; var want := {}; var need := 0.0; var still := speed < 0.12
		for h: String in ["l", "r"]:
			var f: Dictionary = foot[h]; var l: Limb = leg[h]; var at: Transform3D = stand[h]; var w := g * at.origin; var b := (g.basis * at.basis).orthonormalized(); var o: Dictionary = foot["r" if h == "l" else "l"]; var was: Vector3 = f.was; var v: Vector3 = (w - was) / maxf(d, 0.001) if was.is_finite() else Vector3.ZERO; f.was = w; v.y = 0.0; var high: float = at.origin.y - rest[l.c].y
			if (f.p as Vector3).distance_to(w) > 0.7 * k: f.on = false; f.off = Vector3.ZERO; f.bo = 0.0; f.step = -1.0
			if f.step >= 0.0:
				f.step += d / 0.30; var t := smoothstep(0.0, 1.0, minf(f.step, 1.0)); f.p = (f.from as Vector3).lerp(w, t); f.b = Basis(Quaternion(f.fb).slerp(Quaternion(b), t)); var up := sin(PI * minf(f.step, 1.0)) * 0.05 * k
				if f.step >= 1.0: f.step = -1.0; f.on = true; f.p = w; f.b = b; who.step.emit(w)
				want[h] = [gi * ((f.p as Vector3) + Vector3.UP * up), g.basis.inverse() * (f.b as Basis)]; continue
			var down: bool = high < (0.03 if still else 0.075); var slow: bool = v.length() < (0.42 if not still else 9.0) * maxf(k, 0.6)
			if f.on:
				var e: Vector3 = w - f.p; e.y = 0.0; var a := absf(wrapf(b.get_euler().y - (f.b as Basis).get_euler().y, -PI, PI))
				if still and high < 0.05:
					if (e.length() > 0.085 * k or a > 0.50) and float(o.step) < 0.0: f.step = 0.0; f.from = f.p; f.fb = f.b
				elif not down or not slow or e.length() > 0.14 * k: f.on = false; f.off = Vector3(f.p.x - w.x, 0, f.p.z - w.z); f.bo = 1.0; f.fb = f.b
			elif down and slow and (f.off as Vector3).length() < 0.03: f.on = true; f.p = w + f.off; f.b = b; who.step.emit(w)
			if f.on: f.p.y = w.y; var q: Basis = f.b if still else b; want[h] = [gi * (f.p as Vector3), g.basis.inverse() * q]
			else: f.off = (f.off as Vector3).lerp(Vector3.ZERO, 1.0 - exp(-d * 11.0)); var fp: Vector3 = w + (f.off as Vector3); want[h] = [gi * fp, g.basis.inverse() * b]; f.p = fp
		for h: String in want: var l: Limb = leg[h]; var o := s.get_bone_global_pose(l.a).origin; var q: Vector3 = want[h][0] - o; var r := (l.la + l.lb) * 0.997; need = maxf(need, -q.y - sqrt(maxf(r * r - q.x * q.x - q.z * q.z, 0.0)))
		drop = soft(drop, clampf(need, 0.0, 0.09), d * 14.0) if need < drop else clampf(need, 0.0, 0.09)
		if drop > 0.0005: s.set_bone_pose_position(ix.hips, s.get_bone_pose_position(ix.hips) - Vector3(0, drop, 0))
		for h: String in want: var l: Limb = leg[h]; var kn := s.get_bone_global_pose(l.b); var o := s.get_bone_global_pose(l.a); var fw: Vector3 = (want[h][1] as Basis).orthonormalized() * Vector3(0, 0, 1); solve(l, want[h][0], o.basis * Vector3(0, 0.1, 1) * 0.6 + kn.basis * Vector3(0, 0.1, 1) * 0.3 + Vector3(fw.x, 0, fw.z) * 0.3, (want[h][1] as Basis).orthonormalized())
	func _arms(d: float) -> void:
		var gi := s.global_transform.affine_inverse(); var goal := {}
		for h: String in ["l", "r"]:
			var l: Limb = arm[h]; var w := s.get_bone_global_pose(l.c); var move := Vector3.ZERO
			if reach.has(h) and who.doing: var r: Dictionary = reach[h]; var t := who.doing_t; var k := smoothstep(0.0, 1.0, (t - r["in"] * 0.25) / (r["in"] * 0.75)) * (1.0 - smoothstep(0.0, 0.32, t - r.out)); move = (gi * (r.goal as Vector3) - (r.touch as Vector3)) * k
			if reach.has(h) and who.doing == "point" and move.length() > 0.001: # the finger goes on in the line of the arm, wherever it points
				var S1 := s.get_bone_global_pose(l.a).origin; var far_ := (l.la + l.lb) * 0.965; var to1 := w.origin + move - S1
				if to1.length() > far_: move = S1 + to1.normalized() * far_ - w.origin # shows it, does not try to touch it
				var p0 := (w.origin - S1).normalized(); var p1 := (w.origin + move - S1).normalized()
				if p0.dot(p1) > -0.9: w.basis = Basis(Quaternion(p0, p1)) * w.basis
			pin_w[h] = move_toward(pin_w[h], 1.0 if pin.has(h) else 0.0, d * 4.0)
			if pin.has(h): pin_p[h] = pin[h]
			var eb := w.basis
			if pin_w[h] > 0.0 and (aim.has(h) or float(aim_w[h]) > 0.0): # where the hand looks
				aim_w[h] = move_toward(aim_w[h], 1.0 if aim.has(h) and pin.has(h) else 0.0, d * 3.5)
				if aim.has(h): var fi: Vector3 = (gi.basis * (aim[h][0] as Vector3)).normalized(); var bk: Vector3 = gi.basis * (aim[h][1] as Vector3); bk = (bk - fi * bk.dot(fi)).normalized(); var A := Basis(fi, bk, fi.cross(bk)); var pd: Vector3 = palm[h][0]; var pb: Vector3 = pd.cross(palm[h][1] as Vector3) * (-1.0 if h == "l" else 1.0); aim_b[h] = A * Basis(pd, pb, pd.cross(pb)).transposed()
				eb = Basis(eb.orthonormalized().get_rotation_quaternion().slerp((aim_b[h] as Basis).get_rotation_quaternion(), smoothstep(0.0, 1.0, float(aim_w[h])))); w.basis = eb
			elif pin_w[h] > 0.0 and not _full(h): # an empty hand goes on in the line of its forearm
				var S := s.get_bone_global_pose(l.a).origin; var E := s.get_bone_global_pose(l.b).origin; var g0: Vector3 = gi * (pin_p[h] as Vector3); var f1 := (g0 - (S + g0) * 0.5 + ((S + g0) * 0.5 - E) * 0.35).normalized(); var f0 := (w.origin - E).normalized(); if f0.dot(f1) > -0.98: w.basis = Basis(Quaternion.IDENTITY.slerp(Quaternion(f0, f1), 0.7 * smoothstep(0.0, 1.0, float(pin_w[h])))) * w.basis
			if pin_w[h] > 0.0: var c: Vector3 = w.origin + w.basis * ((rest[ix["grip_" + h]] as Vector3) - (rest[l.c] as Vector3)); move = move.lerp(gi * (pin_p[h] as Vector3) - c, smoothstep(0.0, 1.0, pin_w[h]))
			if move.length() > 0.001: goal[h] = [w.origin + move, w.basis, s.get_bone_global_pose(l.b).origin]
		if goal.is_empty(): return
		var far_ := 0.0; var way := Vector3.ZERO
		for h: String in goal: var l: Limb = arm[h]; var q: Vector3 = goal[h][0] - s.get_bone_global_pose(l.a).origin; var x := q.length() - (l.la + l.lb) * 0.97; if x > far_: far_ = x; way = q
		if far_ > 0.002: var ax := Vector3.UP.cross(Vector3(way.x, 0, way.z)).normalized(); var an := clampf(far_ * 1.5, 0.0, 0.5); for b in ["spine_01", "spine_02", "spine_03"]: add_turn(ix[b], Basis(ax, an / 3.0)); add_turn(ix.head, Basis(ax, -an * 0.6))
		for h: String in goal: var l: Limb = arm[h]; var o := s.get_bone_global_pose(l.a).origin; var side := 1.0 if h == "l" else -1.0; solve(l, goal[h][0], ((goal[h][2] as Vector3) - (o + (goal[h][0] as Vector3)) * 0.5).normalized() + Vector3(side * 0.15, -0.35, -0.1), goal[h][1])
	func _full(h: String) -> bool: # is there something in it?
		for c in s.get_children(): if c is BoneAttachment3D and (c as BoneAttachment3D).bone_name == "grip_" + h and c.get_child_count() > 0: return true
		return false
	func _helpers() -> void:
		for h: String in ["l", "r"]:
			var a: Limb = arm[h]; var l: Limb = leg[h]; var ua := a.u0.transposed().x; var fa := a.f0.transposed().x; var ta := l.u0.transposed().x
			s.set_bone_pose_rotation(ix["elbow_" + h], Quaternion.IDENTITY.slerp(s.get_bone_pose_rotation(a.b), 0.5)); s.set_bone_pose_rotation(ix["knee_" + h], Quaternion.IDENTITY.slerp(s.get_bone_pose_rotation(l.b), 0.5))
			s.set_bone_pose_rotation(ix["lowerarm_tw_" + h], Quaternion(fa, twist(s.get_bone_pose_rotation(a.c), fa) * 0.55)); s.set_bone_pose_rotation(ix["upperarm_tw_" + h], Quaternion(ua, -twist(s.get_bone_pose_rotation(a.a), ua) * 0.55)); s.set_bone_pose_rotation(ix["thigh_tw_" + h], Quaternion(ta, -twist(s.get_bone_pose_rotation(l.a), ta) * 0.5))
