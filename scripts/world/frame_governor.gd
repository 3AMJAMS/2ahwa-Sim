class_name FrameGovernor
extends Node
## Keeps the street smooth on slower phones by itself: when frames run long
## for a few seconds it renders the 3D at a lower resolution (the UI stays
## sharp), and at the lowest step turns the glow off; when there's room again
## it steps back up. Steps are a few seconds apart so it never flickers.

## 3D resolution steps, best first (project default 0.75).
const SCALES := [0.75, 0.66, 0.58, 0.5]
## Average frame times (ms) that move a step down / up.
const SLOW_MS := 36.0
const FAST_MS := 22.0
const WINDOW_SEC := 3.0

var step := 0
var _env: Environment
var _sum := 0.0
var _frames := 0


func _ready() -> void:
	var we := get_tree().get_first_node_in_group("world_env") as WorldEnvironment
	if we:
		_env = we.environment
	_apply()


func _process(delta: float) -> void:
	_sum += delta
	_frames += 1
	if _sum < WINDOW_SEC:
		return
	var avg_ms := _sum / _frames * 1000.0
	_sum = 0.0
	_frames = 0
	if avg_ms > SLOW_MS and step < SCALES.size():
		step += 1
		_apply()
	elif avg_ms < FAST_MS and step > 0:
		step -= 1
		_apply()


## The step past the last scale keeps that scale and drops the glow.
func _apply() -> void:
	get_viewport().scaling_3d_scale = SCALES[mini(step, SCALES.size() - 1)]
	if _env:
		_env.glow_enabled = step < SCALES.size()


func describe() -> String:
	return "%d%%%s" % [roundi(get_viewport().scaling_3d_scale * 100.0), "" if step < SCALES.size() else " no glow"]
