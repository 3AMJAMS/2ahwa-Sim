extends Node3D
## The street view: FIFI parked at the kerb of a four-lane Cairo road, in
## blocks, seen from above in isometric. Owns the camera, the day/night
## light, the traffic, the customers, Sayed, his helper and the cat, what the
## upgrades add round the pitch, and the overlay the HUD labels, speech
## bubbles, patience bars and the making ring sit on. Emits trunk_tapped when
## the player taps the trunk; customers report their own taps.

signal trunk_tapped
## Five quick taps on the day/clock/money line: the hidden "start over".
signal reset_requested
## Holding the day/clock/money line for a second: show or hide the FPS meter.
signal fps_toggle_requested

## Screen pixels per metre: close enough that FIFI, Sayed and what the
## upgrades add read clearly, with the road and the far shops behind.
const PX_PER_M := 175.0
## The ground point at the centre of the screen: FIFI's tail, the pavement
## where customers stand and the seating all fit on a phone.
const CAM_TARGET := Vector3(1.6, 0.0, 0.4)
## FIFI's spot in the kerb lane, and where Sayed's chair stands.
const FIFI_TILE := Vector2(0.94, 0.94)
const CHAIR_AT := Vector3(1.05, Street3D.KERB_H, 2.55)

var interactive := true
var camera := Camera3D.new()
## The 2D layer over the street: HUD labels, bubbles and patience bars.
var overlay := CanvasLayer.new()
var ui := Control.new()
var hint_label := Label.new()
var wallet_label := Label.new()
var street := Street3D.new()
var fifi := Fifi3D.new()
## Customers walking up to the trunk; main.gd drives the orders.
var queue := CustomerQueue.new()
## Who makes the drinks at the trunk (Sayed, or the helper once hired).
var crew := StandCrew.new()
## True while there's an order nobody's making: the trunk pulses.
var invite := false

var _traffic := Traffic.new()
var _furniture := SidewalkFurniture.new()
var _decor := StandDecor.new()
## The ring over the trunk that fills while a drink is made.
var _ring := Control.new()
var _ring_k := -1.0
var _cat := StreetCat.new()
var _daylight := DayLight3D.new()
var _pulse_t := 0.0
var _wallet_taps := 0
var _wallet_tap_at := 0
## When the finger went down on the money line (-1 when it's up or used).
var _wallet_hold_at := -1


func _ready() -> void:
	add_child(_daylight)
	add_child(street)
	fifi.position = Street3D.tile(FIFI_TILE.x, FIFI_TILE.y)
	add_child(fifi)
	# The street's cat, asleep on FIFI's roof, lying along the car.
	_cat.position = fifi.roof_spot()
	_cat.rotation_degrees.y = -70
	fifi.add_child(_cat)
	fifi.brewing = false
	_furniture.position = CHAIR_AT
	_furniture.rotation_degrees.y = 40
	add_child(_furniture)
	crew.fifi = fifi
	crew.sitting_sayed = _furniture.sayed
	add_child(crew)
	crew.set_helper(Economy.level("helper"))
	Economy.upgraded.connect(func(id: String, lv: int) -> void:
		if id == "helper":
			crew.set_helper(lv))
	add_child(_decor)
	add_child(_traffic)
	queue.traffic = _traffic
	queue.host = self
	add_child(queue)
	# Sayed looks round at whoever's just walked up.
	queue.customer_ordered.connect(func(c: Customer) -> void: _furniture.sayed.glance(c.head_point(), 3.0))
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.keep_aspect = Camera3D.KEEP_WIDTH
	camera.rotation_degrees = Vector3(-30, 45, 0)
	camera.near = 1.0
	camera.far = 90.0
	add_child(camera)
	_build_overlay()
	Economy.currency_changed.connect(_pop_wallet.unbind(1))
	Economy.currency_changed.connect(_update_wallet.unbind(1))
	DayClock.minute_changed.connect(_relight)
	get_viewport().size_changed.connect(_recenter)
	visibility_changed.connect(_on_visibility_changed)
	_recenter()
	_relight()
	camera.make_current()


func _build_overlay() -> void:
	overlay.layer = 1
	add_child(overlay)
	ui.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ui.mouse_filter = Control.MOUSE_FILTER_IGNORE
	overlay.add_child(ui)
	for label in [hint_label, wallet_label]:
		label.set_anchors_preset(Control.PRESET_CENTER)
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		label.add_theme_color_override("font_outline_color", Color(0.05, 0.04, 0.08, 0.9))
		label.add_theme_constant_override("outline_size", 12)
		overlay.add_child(label)
	hint_label.offset_left = -480
	hint_label.offset_right = 480
	hint_label.offset_top = 540
	hint_label.offset_bottom = 680
	hint_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hint_label.add_theme_color_override("font_color", Color(1, 0.784, 0.38))
	hint_label.text = tr("UI_WAITING_CUSTOMERS")
	_ring.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ring.size = Vector2(120, 120)
	_ring.visible = false
	_ring.draw.connect(_draw_ring)
	ui.add_child(_ring)
	wallet_label.offset_left = -480
	wallet_label.offset_right = 480
	wallet_label.offset_top = -820
	wallet_label.offset_bottom = -720
	wallet_label.add_theme_color_override("font_color", Color(0.95, 0.93, 0.88))
	wallet_label.mouse_filter = Control.MOUSE_FILTER_STOP
	wallet_label.gui_input.connect(_on_wallet_input)


func _process(delta: float) -> void:
	_pulse_t += delta
	if _wallet_hold_at >= 0 and Time.get_ticks_msec() - _wallet_hold_at > 900:
		_wallet_hold_at = -1
		fps_toggle_requested.emit()
	fifi.trunk_glow = (0.3 + 0.7 * (sin(_pulse_t * 3.0) * 0.5 + 0.5)) if invite and interactive and visible else 0.0
	if _ring.visible:
		_ring.position = screen_point(trunk_mouth() + Vector3(0.3, 1.5, 0.3)) - _ring.size * 0.5
		_ring.queue_redraw()


## World point to overlay (logical screen) coordinates.
func screen_point(world: Vector3) -> Vector2:
	return camera.unproject_position(world)


## Screen rect round a world-space box, for taps and the tutorial's spotlight.
func screen_rect_of(box: AABB) -> Rect2:
	var r := Rect2(screen_point(box.position), Vector2.ZERO)
	for i in 8:
		r = r.expand(screen_point(box.get_endpoint(i)))
	return r


## Screen rect round the trunk, for the tutorial's spotlight.
func trunk_screen_rect() -> Rect2:
	return screen_rect_of(fifi.global_transform * fifi.trunk_aabb())


## Sayed's head in his chair (world space), for people to look at.
func sayed_head() -> Vector3:
	return _furniture.sayed.global_position + Vector3(0, 1.1, 0)


## Where drinks leave the trunk (world space).
func trunk_mouth() -> Vector3:
	return fifi.global_transform * fifi.trunk_mouth()


## The line of guidance under FIFI ("tap the trunk", "serve the customer"...).
func set_hint(text: String) -> void:
	hint_label.text = text


func set_interactive(value: bool) -> void:
	interactive = value
	hint_label.visible = value


func _on_visibility_changed() -> void:
	overlay.visible = visible
	if visible:
		camera.make_current()
		_daylight.apply()


## Makes a drink at the trunk in `secs`, with the ring over it filling up.
func make_drink(secs: float) -> void:
	_ring_k = 0.0
	_ring.visible = true
	var t := create_tween()
	t.tween_property(self, "_ring_k", 1.0, secs)
	await crew.make(secs)
	_ring.visible = false
	_ring_k = -1.0


func _draw_ring() -> void:
	var c := _ring.size * 0.5
	_ring.draw_circle(c, 46.0, Color(0.1, 0.06, 0.03, 0.75))
	_ring.draw_arc(c, 36.0, 0.0, TAU, 40, Color(1, 1, 1, 0.18), 10.0, true)
	if _ring_k > 0.0:
		_ring.draw_arc(c, 36.0, -PI * 0.5, -PI * 0.5 + TAU * _ring_k, 40, Color(1.0, 0.78, 0.3), 10.0, true)


func _recenter() -> void:
	var vis := get_viewport().get_visible_rect().size
	camera.size = vis.x / PX_PER_M
	camera.position = CAM_TARGET + camera.basis.z * 40.0


func _relight() -> void:
	var dark := DayClock.darkness()
	street.set_time(dark)
	fifi.set_time(dark)
	_decor.set_time(dark)
	Vox.set_glow("glow/head", lerpf(0.0, 2.2, dark))
	_update_wallet()


## Taps on the street: the nearest customer or car under the finger, else
## the trunk; Sayed raises his glass and says something, the cat wakes.
func _unhandled_input(event: InputEvent) -> void:
	if not interactive or not visible:
		return
	if not (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT):
		return
	var from := camera.project_ray_origin(event.position)
	var dir := camera.project_ray_normal(event.position)
	var best: Customer = null
	var best_d := INF
	for c in queue.customers():
		var hit: Variant = c.world_aabb().grow(0.12).intersects_ray(from, dir)
		if hit != null:
			var d := from.distance_to(hit)
			if d < best_d:
				best_d = d
				best = c
	var trunk: Variant = (fifi.global_transform * fifi.trunk_aabb()).grow(0.15).intersects_ray(from, dir)
	if best and (trunk == null or best_d <= from.distance_to(trunk) + 0.6):
		get_viewport().set_input_as_handled()
		best.tapped.emit()
		return
	if trunk != null:
		get_viewport().set_input_as_handled()
		trunk_tapped.emit()
		return
	var sayed := AABB(_furniture.sayed.global_position + Vector3(-0.4, 0.0, -0.4), Vector3(0.8, 1.35, 0.8))
	if _furniture.sayed.visible and sayed.intersects_ray(from, dir) != null:
		get_viewport().set_input_as_handled()
		_furniture.sayed.cheers()
		_say(tr("SAYED_LINE_%d" % (randi() % 6 + 1)), sayed_head() + Vector3(0, 0.35, 0))
		return
	var cat_at: Vector3 = fifi.global_transform * fifi.roof_spot()
	if AABB(cat_at + Vector3(-0.35, -0.05, -0.35), Vector3(0.7, 0.35, 0.7)).intersects_ray(from, dir) != null:
		get_viewport().set_input_as_handled()
		_cat.poke()


## A speech bubble over a world point that fades after a couple of seconds.
func _say(text: String, at: Vector3) -> void:
	var bubble := PanelContainer.new()
	var style := StyleBoxFlat.new()
	style.bg_color = Color("f6ecd6")
	style.border_color = Color("7a5a2e")
	style.set_border_width_all(3)
	style.set_corner_radius_all(18)
	style.content_margin_left = 16
	style.content_margin_right = 16
	style.content_margin_top = 8
	style.content_margin_bottom = 8
	bubble.add_theme_stylebox_override("panel", style)
	bubble.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var label := Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", 26)
	label.add_theme_color_override("font_color", Color("3a2412"))
	bubble.add_child(label)
	ui.add_child(bubble)
	bubble.reset_size()
	bubble.position = screen_point(at) - Vector2(bubble.size.x * 0.5, bubble.size.y)
	var t := create_tween()
	t.tween_interval(2.2)
	t.tween_property(bubble, "modulate:a", 0.0, 0.4)
	t.tween_callback(bubble.queue_free)


## A quick bounce on the wallet whenever the money changes.
func _pop_wallet() -> void:
	wallet_label.pivot_offset = wallet_label.size * 0.5
	var t := create_tween()
	t.tween_property(wallet_label, "scale", Vector2(1.18, 1.18), 0.12).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.tween_property(wallet_label, "scale", Vector2.ONE, 0.25)


func _update_wallet() -> void:
	wallet_label.text = "%s   ·   %s   ·   %s" % [
		tr("UI_DAY").format({"day": GameData.ar_digits(Economy.day_number)}),
		DayClock.clock_text(),
		tr("UI_WALLET").format({"amount": GameData.ar_digits(Economy.currency_egp)}),
	]


func _on_wallet_input(event: InputEvent) -> void:
	if not (event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT):
		return
	if not event.pressed:
		_wallet_hold_at = -1
		return
	var now := Time.get_ticks_msec()
	_wallet_hold_at = now
	_wallet_taps = _wallet_taps + 1 if now - _wallet_tap_at < 600 else 1
	_wallet_tap_at = now
	if _wallet_taps >= 5:
		_wallet_taps = 0
		reset_requested.emit()
