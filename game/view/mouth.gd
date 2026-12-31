class_name Mouth
extends Node3D
## The giant smiling face behind the door. The middle of its lips is this node's origin, it looks along +z.
##   var m := Mouth.new(); add_child(m); m.build(10.0)     10 times life size: the lips are half a metre wide
##   m.smile(k)   0 nothing, 0.4 a closed smile, 1 all its teeth, up to 2: it goes on where a smile should stop
##   m.open(k)    the jaw, 0..1     m.chew()   three slow bites     m.look(point)   the eyes, if it has any
##   m.breathe(dt)   every frame (done for you unless `own_time` is false)
## The teeth meet by themselves a moment after the lips have parted.

const JAW := Vector3(0, 0.0379, -0.0880)
const OPEN := 20.0
const EYE := Vector3(0.02908, 0.07005, -0.02194)
var size := 10.0
var pace := 1.0 ## how fast it gets to where you want it
var own_time := true
var breath := 1.0
var now := {smile = 0.0, part = 0.0, open = 0.0, wide = 0.0}
var want := {smile = 0.0, part = 0.0, open = 0.0, wide = 0.0}
var eyes: Array[Eye] = []
var jaw := Node3D.new()
var skin: ShaderMaterial
var _in: Array[ShaderMaterial] = []
var _shape := {} ## name -> [[mesh, index]...]
var _t := 0.0
var _chew := -1.0
var _click := 0.0

func build(size_ := 10.0, with_eyes := true) -> Mouth:
	size = size_; var root: Node3D = load("res://assets/models/mouth_face.glb").instantiate(); add_child(root); root.scale = Vector3.ONE * size; root.add_child(jaw); jaw.position = JAW
	skin = Eye._mat("face", {col_map = "face_col", nrm_map = "face_nrm", fold_map = "face_fold", pore_map = "skin_nrm"}); var tooth := Eye._mat("tooth", {col_map = "teeth_col", nrm_map = "teeth_nrm"}); var gum := _wet(0); var raw := _wet(1); var ton := _wet(2); var film := Eye._mat("film", {rough = 0.10, uneven = 0.004, amount = 1.6})
	_in = [tooth, gum, raw, ton, skin]; var by := {m_skin = skin, m_teeth_u = tooth, m_teeth_l = tooth, m_gum_u = gum, m_gum_l = gum, m_palate = raw, m_throat = raw, m_tongue_l = ton, m_spit = film}
	for mi: MeshInstance3D in root.find_children("*", "MeshInstance3D", true, false):
		mi.material_override = by[String(mi.name)]; if mi.name == "m_spit": mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		for i in mi.get_blend_shape_count(): var n := String((mi.mesh as ArrayMesh).get_blend_shape_name(i)); if not _shape.has(n): _shape[n] = []
		for i in mi.get_blend_shape_count(): _shape[String((mi.mesh as ArrayMesh).get_blend_shape_name(i))].append([mi, i])
		if String(mi.name).ends_with("_l"): mi.reparent(jaw, false); mi.position = -JAW
	if with_eyes:
		for sx in [-1.0, 1.0]: var e := Eye.new(); root.add_child(e); e.position = EYE * Vector3(sx, 1, 1); e.build(0.0119, sx > 0.0); e.bare(); e.blinks = false; e.rng.seed = 9; eyes.append(e)
	_apply(); return self
func _wet(k: int) -> ShaderMaterial: return Eye._mat("wet", {pore_map = "skin_nrm", vein_map = "eye_white", kind = k})

func smile(k: float) -> void: want.smile = clampf(k, 0.0, 1.0); want.part = 0.95 * smoothstep(0.42, 1.0, k); want.wide = clampf(k - 1.0, 0.0, 1.0)
func open(k: float) -> void: want.open = clampf(k, 0.0, 1.0); if k > 0.05: want.part = maxf(want.part, 0.5 * minf(1.0, k * 3.0))
func chew() -> void: if _chew < 0.0: _chew = 0.0
func look(p: Vector3) -> void: for e in eyes: e.look(p)
func set_tint(c: Color) -> void: skin.set_shader_parameter("tint", c)

func _process(dt: float) -> void: if own_time: breathe(dt)
## One frame of being alive: breath, and on the way to what was asked of it
func breathe(dt: float) -> void:
	if skin == null: return
	_t += dt; for k in now: now[k] = lerpf(now[k], want[k], 1.0 - exp(-dt * pace * {smile = 1.6, part = 1.9, open = 2.2, wide = 0.9}[k]))
	if _chew >= 0.0: _chew += dt / 1.05; if _chew > 3.0: _chew = -1.0
	_apply()
func _apply() -> void:
	var b := 0.5 - 0.5 * cos(fposmod(_t / 4.6, 1.0) ** 0.8 * TAU); b *= breath # in quickly, out slowly
	var c := 0.0; var side := 0.0
	if _chew >= 0.0: var q := fposmod(_chew, 1.0); c = pow(sin(clampf(q / 0.86, 0.0, 1.0) * PI), 1.4) * 0.34; side = sin(q * TAU) * 0.0030
	var met := smoothstep(0.25, 0.65, now.part); var o: float = clampf(now.open + c + 0.055 * (1.0 - met) + 0.022 * b * (1.0 - 0.7 * met * (1.0 - smoothstep(0.0, 0.2, now.open))), 0.0, 1.1)
	var wide_open := smoothstep(0.15, 0.8, float(now.open)) # nobody can laugh and open wide at once: both together would fold the cheeks over the lip
	var v := {smile = now.smile * (1.0 - 0.8 * wide_open) + 0.02 * b, part = clampf(minf(now.part, lerpf(1.1, 0.52, wide_open)) + 0.05 * b - 0.5 * c * (1.0 - now.open), 0.0, 1.1), open = o, wide = now.wide * (1.0 - wide_open)}
	for n: String in _shape: for s in _shape[n]: (s[0] as MeshInstance3D).set_blend_shape_value(s[1], v.get(n, 0.0))
	jaw.rotation = Vector3(deg_to_rad(OPEN) * o, side * 6.0, 0); jaw.position = JAW + Vector3(side, 0, 0); skin.set_shader_parameter("smile", now.smile * 0.9 + now.wide * 0.4)
	var light := clampf(0.22 + 0.55 * v.part + 0.9 * o, 0.0, 1.0); for m in _in: m.set_shader_parameter("dim", light)
