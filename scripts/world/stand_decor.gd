class_name StandDecor
extends Node3D
## Sayed's pitch round FIFI: the everyday clutter of a tea stand (the bucket
## the glasses are washed in, a crate of clean glasses, the water jerrycan,
## the power cable borrowed from the street lamp), and what the upgrades add,
## so the shop shows on the street:
##   chairs  1: a stool table and two monobloc chairs on the pavement
##           2: a second table and two more chairs
##           3: a striped umbrella over the first table
##   sign    1: an A-frame chalk board by the kerb
##           2: a tall feather flag
##           3: a neon شاي on top of the flag pole
##   lights  1: a string of bulbs from the lamp post to FIFI's raised hatch
##           2: a pole by the tables and a second string over them
##           3: bunting and a hanging فانوس
## Rebuilt whenever a level changes; one mesh, so a few draw calls at most.
## Built in street space.

const PLASTIC := Color("eeeae2")
const STOOL := Color("2f6fb3")
const WOOD := Color("8a5a32")
const WIRE := Color("1d1b20")
const BULBS := [Color("ffd27a"), Color("ff7a5a"), Color("7ad0ff"), Color("9aff7a"), Color("ffe9b0")]
const FLAGS := [Color("c8322b"), Color("f2d24a"), Color("2a6ab0"), Color("3b8a5a"), Color("f1ede4")]
## The street lamp by FIFI's nose (Street3D.LAMPS[0]) and the
## tip of her raised hatch, where the strings of bulbs hang from.
const LAMP_HOOK := Vector3(-1.72, 3.0, 2.2)
const HATCH_HOOK := Vector3(2.45, 2.02, 1.25)
## The seating sits on the wide pavement past the customers' path (z 3.4),
## inside the street camera's view (which runs diagonally, x - z ≈ -2..4).
const TABLES := [Vector3(3.3, 0.0, 4.7), Vector3(4.7, 0.0, 5.15)]
const POLE_AT := Vector3(6.2, 0.0, 4.9)
const A_FRAME_AT := Vector3(3.75, 0.0, 1.65)
const FLAG_AT := Vector3(6.95, 0.0, 3.0)
## Signs turn to face the camera.
const FACING := Basis(Vector3.UP, PI * 0.25)

var _mesh: MeshInstance3D
var _labels: Array[Label3D] = []


func _ready() -> void:
	position = Vector3.ZERO
	Economy.upgraded.connect(func(_id: String, _lv: int) -> void: rebuild())
	rebuild()


func set_time(dark: float) -> void:
	Vox.set_glow("glow/fairy", lerpf(0.5, 2.6, dark))
	Vox.set_glow("glow/neon", lerpf(0.8, 3.0, dark))


func rebuild() -> void:
	if _mesh:
		_mesh.queue_free()
		_mesh = null
	for l in _labels:
		l.queue_free()
	_labels.clear()
	var v := Vox.new()
	_pitch(v)
	var chairs := Economy.level("chairs")
	var sign := Economy.level("sign")
	var lights := Economy.level("lights")
	var k := Street3D.KERB_H
	if chairs >= 1:
		_table_set(v, TABLES[0] + Vector3(0, k, 0), 0.2)
	if chairs >= 2:
		_table_set(v, TABLES[1] + Vector3(0, k, 0), -0.35)
	if chairs >= 3:
		_umbrella(v, TABLES[0] + Vector3(0, k, 0))
	if sign >= 1:
		_a_frame(v, A_FRAME_AT + Vector3(0, k, 0))
	if sign >= 2:
		_flag(v, FLAG_AT + Vector3(0, k, 0), sign >= 3)
	if lights >= 1:
		_string(v, LAMP_HOOK, HATCH_HOOK, 0.45, 14, lights >= 3)
	if lights >= 2:
		_pole(v, POLE_AT + Vector3(0, k, 0))
		_string(v, HATCH_HOOK + Vector3(0.05, 0, 0.05), POLE_AT + Vector3(0, k + 2.3, 0), 0.4, 13, lights >= 3)
	if lights >= 3:
		var mid := (HATCH_HOOK + Vector3(0.05, 0, 0.05)).lerp(POLE_AT + Vector3(0, k + 2.3, 0), 0.55) + Vector3(0, -0.4, 0)
		_lantern(v, mid + Vector3(0, -0.75, 0))
	_mesh = v.into(self, "Decor")


## The stand's everyday clutter on the kerb by FIFI.
func _pitch(v: Vox) -> void:
	var k := Street3D.KERB_H
	# The washing-up bucket, glasses soaking in it.
	var b := Vector3(2.62, k, 2.45)
	v.cyl(b, 0.15, 0.18, 0.28, Color("3a8ac8"), 10)
	v.cyl(b + Vector3(0, 0.27, 0), 0.185, 0.185, 0.02, Color("2f6fb3"), 10)
	v.cyl(b + Vector3(0, 0.22, 0), 0.165, 0.165, 0.01, Color("a8c8d8"), 10)
	for i in 3:
		var a := TAU * i / 3.0
		v.cyl(b + Vector3(cos(a) * 0.07, 0.18, sin(a) * 0.07), 0.028, 0.032, 0.07, Color("dfe9ef"), 6)
	# A red crate of clean glasses and the water jerrycan.
	var c := Vector3(0.3, k, 1.95)
	v.box(c + Vector3(-0.22, 0, -0.15), c + Vector3(0.22, 0.2, 0.15), Color("c8322b"))
	v.box(c + Vector3(-0.2, 0.06, 0.15), c + Vector3(0.2, 0.14, 0.152), Color("a82a22"))
	for x in 4:
		for z in 3:
			v.cyl(c + Vector3(-0.15 + x * 0.1, 0.2, -0.09 + z * 0.09), 0.03, 0.03, 0.05, Color("e8eef2"), 6)
	var j := Vector3(0.8, k, 1.78)
	v.rbox(j + Vector3(-0.12, 0, -0.08), j + Vector3(0.12, 0.34, 0.08), 0.03, Color("2f6fb3"), "z", 1)
	v.cyl(j + Vector3(0.06, 0.34, 0), 0.03, 0.03, 0.04, Color("f2c230"), 6)
	v.box(j + Vector3(-0.08, 0.34, -0.015), j + Vector3(0.01, 0.38, 0.015), Color("2f6fb3"))
	# Power for the bulbs, taken from the street lamp: a box taped to the
	# pole and a cable sagging over to FIFI's roof.
	var pole := Vector3(-1.72, 2.1, 2.2)
	v.box(pole + Vector3(-0.06, -0.08, -0.04), pole + Vector3(0.06, 0.08, 0.04), Color("3a3a40"))
	_cable(v, pole, Vector3(1.6, 1.5, 0.95), 0.35)
	_cable(v, pole + Vector3(0, -0.08, 0), pole + Vector3(0, -2.05, 0), 0.0)


func _cable(v: Vox, a: Vector3, b: Vector3, sag: float) -> void:
	var n := 10
	var prev := a
	for i in range(1, n + 1):
		var s := float(i) / n
		var p := a.lerp(b, s) + Vector3(0, -sag * 4.0 * s * (1.0 - s), 0)
		v.rod(prev, p, 0.008, WIRE, 3)
		prev = p


## A blue woven-look stool table with two white monobloc chairs.
func _table_set(v: Vox, at: Vector3, turn: float) -> void:
	v.push_at(at, Vector3(0, rad_to_deg(turn), 0))
	v.cyl(Vector3(0, 0.0, 0), 0.2, 0.15, 0.06, STOOL.darkened(0.2), 12)
	v.cyl(Vector3(0, 0.06, 0), 0.13, 0.17, 0.32, STOOL, 12)
	v.cyl(Vector3(0, 0.38, 0), 0.24, 0.24, 0.04, STOOL.lightened(0.1), 12)
	# Two glasses of tea left on it.
	for x in [-0.08, 0.09]:
		v.cyl(Vector3(x, 0.42, 0.04), 0.025, 0.03, 0.07, Color("9c3d16"), 8)
	for side in [-1.0, 1.0]:
		_chair(v, Vector3(side * 0.5, 0, 0.05), -side * PI * 0.5)
	v.pop()


func _chair(v: Vox, at: Vector3, yaw: float) -> void:
	v.push_at(at, Vector3(0, rad_to_deg(yaw), 0))
	for x in [-0.17, 0.17]:
		for z in [-0.16, 0.16]:
			v.rod(Vector3(x * 1.15, 0, z * 1.15), Vector3(x, 0.42, z), 0.022, PLASTIC.darkened(0.06), 5)
	v.rbox(Vector3(-0.21, 0.42, -0.2), Vector3(0.21, 0.46, 0.2), 0.03, PLASTIC, "x", 1)
	# The back: a curved slatted shell leaning back.
	v.push_at(Vector3(0, 0.46, -0.19), Vector3(-12, 0, 0))
	v.rbox(Vector3(-0.2, 0, -0.03), Vector3(0.2, 0.4, 0.0), 0.02, PLASTIC, "z", 1)
	for x in [-0.1, 0.0, 0.1]:
		v.box(Vector3(x - 0.02, 0.14, -0.031), Vector3(x + 0.02, 0.32, 0.001), PLASTIC.darkened(0.25))
	v.pop()
	v.pop()


func _umbrella(v: Vox, at: Vector3) -> void:
	v.rod(at + Vector3(0, 0.42, 0), at + Vector3(0, 2.15, 0), 0.02, Color("c9ced6"), 6)
	var n := 12
	for i in n:
		var a0 := TAU * i / n
		var a1 := TAU * (i + 1) / n
		var tip := at + Vector3(0, 2.25, 0)
		var p0 := at + Vector3(cos(a0) * 0.95, 1.85, sin(a0) * 0.95)
		var p1 := at + Vector3(cos(a1) * 0.95, 1.85, sin(a1) * 0.95)
		var col := Color("c8322b") if i % 2 == 0 else Color("f1ede4")
		v.poly([tip, p1, p0], col, Vector3.UP)
		v.poly([tip, p0, p1], col.darkened(0.3), Vector3.DOWN)


## A chalk A-frame with the day's offer on it.
func _a_frame(v: Vox, at: Vector3) -> void:
	v.push_at(at, Vector3(0, 45, 0))
	for s in [1.0, -1.0]:
		v.push_at(Vector3(0, 0, s * 0.02), Vector3(s * -14, 0, 0))
		v.box(Vector3(-0.3, 0.0, -0.015), Vector3(0.3, 0.8, 0.015), WOOD)
		v.box(Vector3(-0.26, 0.06, -0.018 if s < 0 else 0.015), Vector3(0.26, 0.74, -0.015 if s < 0 else 0.018), Color("23262a"))
		v.pop()
	v.pop()
	_label("شاي وقهوة\nبالكوباية", at + FACING * Vector3(0.0, 0.42, 0.17), 45.0, 0.0028, Color("f4efe6"))


## A tall feather flag in FIFI's yellow, and the neon on top at level 3.
func _flag(v: Vox, at: Vector3, neon: bool) -> void:
	v.cyl(at, 0.16, 0.16, 0.05, Color("3a3a40"), 10)
	v.rod(at, at + Vector3(0, 2.6, 0), 0.016, Color("c9ced6"), 6)
	v.push_at(at, Vector3(0, 45, 0))
	var edge: Array = []
	for i in 9:
		var s := i / 8.0
		edge.append(Vector3(0.05 + 0.4 * sin(s * PI), 0.9 + s * 1.6, 0.0))
	for i in edge.size() - 1:
		var a: Vector3 = edge[i]
		var b: Vector3 = edge[i + 1]
		var pa := Vector3(0.02, a.y, 0.0)
		var pb := Vector3(0.02, b.y, 0.0)
		v.quad(pa, a, b, pb, Color("e9b42c"), Vector3.BACK)
		v.quad(pb, b, a, pa, Color("c8902a"), Vector3.FORWARD)
	if neon:
		v.use("glow/neon")
		v.rbox(Vector3(-0.32, 2.62, -0.04), Vector3(0.32, 2.92, 0.04), 0.04, Color("ff4fa0"), "z", 2)
		v.use("solid")
	v.pop()
	_label("فيفي", at + FACING * Vector3(0.24, 1.7, 0.02), 45.0, 0.003, Color("3a2412"))
	if neon:
		_label("شاي", at + FACING * Vector3(0.0, 2.77, 0.06), 45.0, 0.0032, Color("fff3c4"))


func _pole(v: Vox, at: Vector3) -> void:
	v.cyl(at, 0.12, 0.12, 0.08, Color("6a6a70"), 8)
	v.rod(at, at + Vector3(0, 2.4, 0), 0.03, WOOD, 6)


## A sagging string of coloured bulbs from `a` to `b`.
func _string(v: Vox, a: Vector3, b: Vector3, sag: float, bulbs: int, flags: bool) -> void:
	var pts: Array = []
	var n := 16
	for i in n + 1:
		var t := float(i) / n
		pts.append(a.lerp(b, t) + Vector3(0, -sag * 4.0 * t * (1.0 - t), 0))
	for i in n:
		v.rod(pts[i], pts[i + 1], 0.006, WIRE, 3)
	for i in bulbs:
		var t := (i + 0.5) / bulbs
		var p := a.lerp(b, t) + Vector3(0, -sag * 4.0 * t * (1.0 - t) - 0.05, 0)
		v.use("glow/fairy")
		v.ball(p, Vector3(0.03, 0.04, 0.03), BULBS[i % BULBS.size()], 6, 3)
		v.use("solid")
		if flags and i % 2 == 0:
			var q := p + Vector3(0, 0.03, 0)
			var dir := (b - a).normalized() * 0.09
			v.poly([q - dir, q + dir, q + Vector3(0, -0.2, 0)], FLAGS[int(i * 0.5) % FLAGS.size()], Vector3(1, 0, 1).normalized())
			v.poly([q + dir, q - dir, q + Vector3(0, -0.2, 0)], FLAGS[int(i * 0.5) % FLAGS.size()].darkened(0.2), Vector3(-1, 0, -1).normalized())


## A Ramadan-style فانوس hanging off the string.
func _lantern(v: Vox, at: Vector3) -> void:
	v.rod(at + Vector3(0, 0.42, 0), at + Vector3(0, 0.75, 0), 0.005, WIRE, 3)
	v.cyl(at + Vector3(0, 0.0, 0), 0.07, 0.11, 0.06, Color("b6892f"), 8)
	v.use("glow/fairy")
	v.cyl(at + Vector3(0, 0.06, 0), 0.11, 0.11, 0.2, Color("ff9a3a"), 8)
	v.use("solid")
	v.lathe([Vector2(0.12, 0.26), Vector2(0.06, 0.36), Vector2(0.02, 0.42)], 8, Color("b6892f"))


func _label(text: String, at: Vector3, yaw_deg: float, px: float, col: Color) -> void:
	var l := Label3D.new()
	l.text = text
	l.font = preload("res://assets/ui/main_theme.tres").default_font
	l.font_size = 64
	l.pixel_size = px
	l.outline_size = 0
	l.modulate = col
	l.position = at
	l.rotation_degrees.y = yaw_deg
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(l)
	_labels.append(l)
