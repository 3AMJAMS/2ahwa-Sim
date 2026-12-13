class_name StandCrew
extends Node3D
## Who makes the drinks at FIFI's trunk. Until a helper is hired Sayed gets
## up out of his lawn chair and works the gas ring himself; once there's a
## helper, the lad does it and Sayed stays sitting with his tea. While a
## drink is on, the worker stands at the tail, one hand on the كنكة and the
## other stirring, and the kanaka steams. Built in street space.

## Where the worker stands, at the tail's pavement-side corner (the car that
## pulls in behind FIFI stops clear of it), and what he faces.
const WORK_AT := Vector3(2.62, 0.0, 1.16)
const TRUNK := Vector3(1.9, 0.9, 0.55)
## Where the helper waits between orders, on the kerb by the tail.
const HELPER_REST := Vector3(3.15, Street3D.KERB_H, 1.95)
const WALK_SPEED := 2.4

var fifi: Fifi3D
## Sayed in his chair (hidden while he's up making a drink).
var sitting_sayed: SayedFigure
var busy := false

var _sayed := VoxPerson.new()
var _helper: VoxPerson
var _walking: VoxPerson


func _ready() -> void:
	_sayed.build(VoxPerson.sayed_look())
	_place(_sayed, WORK_AT, TRUNK)
	_sayed.visible = false
	add_child(_sayed)


## Hires the helper (or keeps him) from the helper upgrade's level.
func set_helper(level: int) -> void:
	if level <= 0 or _helper:
		return
	_helper = VoxPerson.new()
	_helper.build(VoxPerson.helper_look())
	_place(_helper, HELPER_REST, HELPER_REST + Vector3(0.3, 0, 1.0))
	add_child(_helper)


func has_helper() -> bool:
	return _helper != null


## Makes a drink: `secs` at the trunk, walking there and back aside.
func make(secs: float) -> void:
	busy = true
	var w := _helper if _helper else _sayed
	if w == _sayed:
		sitting_sayed.visible = false
		_sayed.visible = true
	else:
		await _walk(w, WORK_AT, TRUNK)
	w.activity = "brew"
	fifi.brewing = true
	await get_tree().create_timer(secs).timeout
	fifi.brewing = false
	w.activity = ""
	if w == _sayed:
		_sayed.visible = false
		sitting_sayed.visible = true
	else:
		_walk(w, HELPER_REST, HELPER_REST + Vector3(0.3, 0, 1.0))
	busy = false


func _walk(p: VoxPerson, to: Vector3, face: Vector3) -> void:
	_face(p, to)
	_walking = p
	var t := create_tween()
	t.tween_property(p, "position", to, p.position.distance_to(to) / WALK_SPEED)
	await t.finished
	if _walking == p:
		_walking = null
	_face(p, face)


func _process(delta: float) -> void:
	if _sayed.visible:
		_sayed.idle(delta)
	if _helper:
		if _walking == _helper:
			_helper.walk(delta)
		else:
			_helper.idle(delta)


static func _place(p: VoxPerson, at: Vector3, face: Vector3) -> void:
	p.position = at
	_face(p, face)


## People face +z when unturned.
static func _face(p: VoxPerson, at: Vector3) -> void:
	var d := at - p.position
	if Vector2(d.x, d.z).length() > 0.01:
		p.rotation.y = atan2(d.x, d.z)
