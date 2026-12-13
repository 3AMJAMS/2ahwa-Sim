extends Node
## Entry point. Runs the shift as a little tea tycoon:
##   one customer at a time pulls up or walks up and shouts an order → tap
##   them (or FIFI's trunk) → Sayed gets up and makes it at the trunk (or the
##   helper, without a tap, once he's hired) → it's handed over and paid.
## Customers who wait too long leave. Money goes on upgrades, the helper and
## new spots (the shop), and the spots pay in every game hour.
## The day ends at 4 am (DayClock.closing_time) or when the player taps
## "go home": the dawn receipt shows the day's takings, the day advances and
## the clock starts again.

enum State { WORLD, GOING_HOME }

## Pay multiplier from how much patience was left when served: from `x` for a
## customer who was about to walk off to `y` for one served straight away.
@export var speed_tip := Vector2(0.75, 1.0)

var state := State.WORLD
var summary := DaySummary.new()
var shop := ShopPanel.new()
## The day ended at 4 am rather than by روّح.
var _closed_by_clock := false
var _last_hour := -1

@onready var world_host: Node3D = $WorldHost
@onready var queue: CustomerQueue = $WorldHost.queue
@onready var fade_rect: ColorRect = $FadeLayer/FadeRect
@onready var fade_label: Label = $FadeLayer/FadeRect/FadeLabel
@onready var anim: AnimationPlayer = $AnimationPlayer
@onready var go_home_button: Button = $Hud/GoHomeButton
@onready var shop_button: Button = $Hud/ShopButton
@onready var vignette: ColorRect = $VignetteLayer/Vignette


func _ready() -> void:
	world_host.trunk_tapped.connect(_on_trunk_tapped)
	go_home_button.pressed.connect(go_home)
	shop_button.pressed.connect(shop.open)
	var shop_layer := CanvasLayer.new()
	shop_layer.layer = 7
	add_child(shop_layer)
	shop_layer.add_child(shop)
	var summary_layer := CanvasLayer.new()
	summary_layer.layer = 9
	add_child(summary_layer)
	summary_layer.add_child(summary)
	DayClock.closing_time.connect(_on_closing_time)
	world_host.reset_requested.connect(_confirm_reset)
	var governor := FrameGovernor.new()
	add_child(governor)
	var fps := FpsMeter.new()
	fps.governor = governor
	add_child(fps)
	world_host.fps_toggle_requested.connect(fps.toggle)
	queue.customer_ordered.connect(_on_customer_ordered)
	queue.customer_left.connect(_on_customer_left)
	queue.customer_tapped.connect(_make)
	DayClock.minute_changed.connect(_on_minute)
	fade_rect.modulate.a = 0.0
	fade_label.visible = false
	_last_hour = floori(DayClock.hour())
	_update_hint()
	_intro.call_deferred()


## Hidden "start over" (five taps on the day/money line): wipes the save
## and restarts, so the tutorial plays again. Handy for testers.
func _confirm_reset() -> void:
	if state != State.WORLD:
		return
	var dialog := ConfirmationDialog.new()
	dialog.dialog_text = tr("UI_RESET_CONFIRM")
	dialog.ok_button_text = tr("UI_RESET_YES")
	dialog.cancel_button_text = tr("UI_RESET_NO")
	add_child(dialog)
	dialog.confirmed.connect(func() -> void:
		Economy.reset()
		DayClock.start_day()
		get_tree().reload_current_scene())
	dialog.canceled.connect(dialog.queue_free)
	dialog.popup_centered()


## First launch: Sayed shows round the street, then the first customer: tap
## them and he makes it. After the first sale, where the money goes and the
## shop.
func _intro() -> void:
	if not Tutorial.pending("ui_intro"):
		return
	await Tutorial.play([
		{"text": tr("TUT_WELCOME")},
		{"text": tr("TUT_HUD"), "target": world_host.wallet_label.get_global_rect},
		{"text": tr("TUT_GO_HOME"), "target": go_home_button.get_global_rect},
	])
	if not Tutorial.pending("ui_intro"):
		return
	if queue.waiting().is_empty():
		await queue.customer_ordered
	var first: Customer = queue.waiting()[0]
	await Tutorial.play([
		{"text": tr("TUT_CUSTOMER"), "target": first.screen_rect, "until": queue.customer_tapped},
	])
	Tutorial.mark("ui_intro")


func _unhandled_input(event: InputEvent) -> void:
	# Keyboard shortcut for desktop testing: Space/Enter makes the order.
	if state == State.WORLD and event.is_action_pressed("ui_accept"):
		get_viewport().set_input_as_handled()
		_on_trunk_tapped()


# --- Orders ------------------------------------------------------------------

func _on_customer_ordered(c: Customer) -> void:
	_update_hint()
	if not Economy.has_helper() or Tutorial.pending("first_serve"):
		return
	# The helper spots the new order and gets on with it.
	await get_tree().create_timer(Economy.helper_reaction()).timeout
	if is_instance_valid(c) and state == State.WORLD:
		_make(c)


func _on_customer_left(c: Customer, angry: bool) -> void:
	if angry:
		Economy.record_order(false)
		_flash_hint(tr("UI_CUSTOMER_GONE"))
	_update_hint()


func _on_trunk_tapped() -> void:
	var c := queue.next_order()
	if c == null:
		_flash_hint(tr("UI_NO_ORDERS"))
		return
	_make(c)


## Makes `c`'s drink at the trunk, then hands it over and takes the money.
func _make(c: Customer) -> void:
	if state != State.WORLD or not c.is_waiting() or c.being_made or world_host.crew.busy:
		return
	c.being_made = true
	_update_hint()
	var secs := GameData.make_seconds(c.item_id)
	if world_host.crew.has_helper():
		secs *= Economy.helper_speed()
	await world_host.make_drink(secs)
	if not is_instance_valid(c) or not c.is_waiting():
		_update_hint()
		return
	await _hand_over(c)
	if not is_instance_valid(c) or not c.is_waiting():
		_update_hint()
		return
	var speed := lerpf(speed_tip.x, speed_tip.y, c.patience / c.patience_max)
	var pay := maxi(1, roundi(GameData.price_for(c.item_id) * speed))
	Economy.add_tips(pay)
	Economy.record_order(true)
	_money_pop(world_host.screen_point(c.head_point()) + Vector2(-90, -120), pay)
	c.being_made = false
	queue.served(c)
	_update_hint()
	if Tutorial.pending("first_serve"):
		Tutorial.mark("first_serve")
	# After the first sale: where the money goes, and the shop (saves from
	# before the shop existed get the shop step on its own).
	var steps := []
	if Tutorial.pending("first_tips"):
		steps.append({"text": tr("TUT_FIRST_TIPS"), "target": world_host.wallet_label.get_global_rect})
	if Tutorial.pending("shop_intro"):
		steps.append({"text": tr("TUT_SHOP"), "target": shop_button.get_global_rect})
	if not steps.is_empty():
		await get_tree().create_timer(0.9).timeout
		await Tutorial.play(steps)
		Tutorial.mark("first_tips")
		Tutorial.mark("shop_intro")


## The drink travels from FIFI's trunk to the customer's hand or car window.
func _hand_over(c: Customer) -> void:
	var item := GameData.get_menu_item(c.item_id)
	var look: Dictionary = item.get("look", {})
	var v := Vox.new()
	if look.get("vessel", "glass") == "cup":
		v.cyl(Vector3(0, 0, 0), 0.07, 0.07, 0.008, Color("ebe6dc"), 10)
		v.cyl(Vector3(0, 0.008, 0), 0.035, 0.045, 0.06, Color("f4f1ea"), 10)
		v.cyl(Vector3(0, 0.06, 0), 0.042, 0.042, 0.004, Color(look.get("foam", "#a0724a")), 10)
	else:
		v.cyl(Vector3(0, 0, 0), 0.034, 0.042, 0.075, Color(look.get("liquid", "#9c3d16")), 8)
		if look.get("ice", false):
			v.cube(Vector3(0.01, 0.08, 0.0), Vector3(0.03, 0.03, 0.03), Color("e8f4ff"))
		v.use("glass").cyl(Vector3(0, 0, 0), 0.04, 0.048, 0.11, Color(0.85, 0.93, 1.0, 0.35), 8)
	var cup := MeshInstance3D.new()
	cup.mesh = v.commit()
	world_host.add_child(cup)
	var from: Vector3 = world_host.trunk_mouth()
	var to: Vector3 = c.handoff_point()
	cup.global_position = from
	var t := create_tween()
	t.tween_method(func(k: float) -> void:
		if is_instance_valid(c):
			to = c.handoff_point()
		cup.global_position = from.lerp(to, k) + Vector3(0, 0.7 * sin(PI * k), 0), 0.0, 1.0, 0.5) \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	t.tween_callback(cup.queue_free)
	await t.finished


## "+12 ج.م" floating up from a screen point.
func _money_pop(at: Vector2, amount: int, size := 52) -> void:
	var pop := Label.new()
	pop.text = "+%s %s" % [GameData.ar_digits(amount), tr("UI_CURRENCY")]
	pop.add_theme_font_size_override("font_size", size)
	pop.add_theme_color_override("font_color", Color(1.0, 0.84, 0.4))
	pop.add_theme_color_override("font_outline_color", Color(0.1, 0.06, 0.02))
	pop.add_theme_constant_override("outline_size", 12)
	pop.mouse_filter = Control.MOUSE_FILTER_IGNORE
	world_host.ui.add_child(pop)
	pop.position = at
	var t := pop.create_tween()
	t.tween_property(pop, "position:y", pop.position.y - 150.0, 1.2).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	t.parallel().tween_property(pop, "modulate:a", 0.0, 0.5).set_delay(0.7)
	t.tween_callback(pop.queue_free)


## On the hour the spots pay in.
func _on_minute() -> void:
	(vignette.material as ShaderMaterial).set_shader_parameter("strength", 0.22 + 0.28 * DayClock.darkness())
	var h := floori(DayClock.hour())
	if h == _last_hour:
		return
	_last_hour = h
	if state != State.WORLD:
		return
	var amount := Economy.collect_spot_income()
	if amount > 0:
		var r: Rect2 = world_host.wallet_label.get_global_rect()
		_money_pop(r.get_center() + Vector2(-60, 40), amount, 40)


func _update_hint() -> void:
	var c := queue.next_order()
	var making: bool = world_host.crew.busy
	for w in queue.waiting():
		making = making or w.being_made
	world_host.invite = c != null and not making
	if making:
		world_host.set_hint(tr("UI_MAKING"))
	elif c != null:
		world_host.set_hint(tr("UI_HELPER_COMING") if Economy.has_helper() else tr("UI_TAP_CUSTOMER"))
	else:
		world_host.set_hint(tr("UI_WAITING_CUSTOMERS"))


func _flash_hint(text: String) -> void:
	world_host.set_hint(text)
	var label: Label = world_host.hint_label
	label.pivot_offset = label.size * 0.5
	var t := create_tween()
	t.tween_property(label, "scale", Vector2(1.1, 1.1), 0.1)
	t.tween_property(label, "scale", Vector2.ONE, 0.2)
	t.tween_interval(1.6)
	t.tween_callback(_update_hint)


## 4 am: the shift's over. If a drink is being made, let it go out first.
func _on_closing_time() -> void:
	while world_host.crew.busy:
		await get_tree().create_timer(0.5).timeout
	if state == State.WORLD:
		_closed_by_clock = true
		go_home()


func go_home() -> void:
	if state != State.WORLD:
		return
	state = State.GOING_HOME
	world_host.set_interactive(false)
	world_host.invite = false
	go_home_button.visible = false
	shop_button.visible = false
	shop.close()
	queue.clear()
	queue.open = false
	# Packing up at dawn: the day's receipt, then on to tomorrow.
	await summary.show_day({"day": Economy.day_number, "amount": Economy.earned_today,
		"served": Economy.served_today, "failed": Economy.failed_today, "closed": _closed_by_clock,
		"spots": Economy.spot_income_today})
	_closed_by_clock = false
	await _fade("fade_out")
	summary.hide_now()
	queue.open = true
	Economy.end_day()
	DayClock.start_day()
	_last_hour = floori(DayClock.hour())
	fade_label.visible = false
	await _fade("fade_in")
	world_host.set_interactive(true)
	go_home_button.visible = true
	shop_button.visible = true
	state = State.WORLD
	_update_hint()


func _fade(anim_name: String) -> void:
	anim.play(anim_name)
	await anim.animation_finished
