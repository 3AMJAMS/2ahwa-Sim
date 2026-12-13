class_name ShopPanel
extends Control
## The shop (المحل): where the day's money goes. Three sections on a sheet
## of Sayed's notebook paper:
##   العربية — upgrades for FIFI's pitch, each with a few levels
##   الصبي  — the helper, who makes drinks without a tap
##   فروع   — new spots that pay in every game hour
## Each row shows what it does, its level, and a price button that lights up
## when there's enough money. The game keeps running behind it.

const PAPER := Color("f6ecd6")
const CARD := Color("fbf5e8")
const INK := Color("3a2412")
const INK_SOFT := Color("7a5a3e")
const LINE := Color("d9c3a0")
const BUY := Color("2f7a4a")
const BUY_OFF := Color("b9ab94")

var _list := VBoxContainer.new()
var _money := Label.new()


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	visible = false
	layout_direction = Control.LAYOUT_DIRECTION_RTL
	# Tap the dimmed street round the sheet to close it.
	var dim := ColorRect.new()
	dim.color = Color(0.03, 0.02, 0.06, 0.55)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.gui_input.connect(func(e: InputEvent) -> void:
		if e is InputEventMouseButton and e.pressed:
			close())
	add_child(dim)
	var sheet := PanelContainer.new()
	sheet.set_anchors_preset(Control.PRESET_FULL_RECT)
	sheet.offset_left = 50
	sheet.offset_right = -50
	sheet.offset_top = 260
	sheet.offset_bottom = -160
	sheet.add_theme_stylebox_override("panel", _box(PAPER, Color("7a5a2e"), 26, 4, 28))
	add_child(sheet)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 18)
	sheet.add_child(col)
	var head := HBoxContainer.new()
	col.add_child(head)
	var title := _label(tr("UI_SHOP_TITLE"), 54, INK)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(title)
	var close_button := _button(tr("UI_SHOP_CLOSE"), Color("8a5a32"))
	close_button.pressed.connect(close)
	head.add_child(close_button)
	_money.add_theme_font_size_override("font_size", 34)
	_money.add_theme_color_override("font_color", BUY)
	col.add_child(_money)
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	col.add_child(scroll)
	_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_list.add_theme_constant_override("separation", 14)
	scroll.add_child(_list)
	Economy.currency_changed.connect(func(_m: int) -> void:
		if visible:
			_refresh())


func open() -> void:
	_refresh()
	visible = true
	modulate.a = 0.0
	create_tween().tween_property(self, "modulate:a", 1.0, 0.15)


func close() -> void:
	visible = false


func _refresh() -> void:
	_money.text = tr("UI_SHOP_MONEY").format({"amount": GameData.ar_digits(Economy.currency_egp)})
	for c in _list.get_children():
		c.queue_free()
	_section(tr("UI_SHOP_STAND"))
	for u in GameData.upgrades:
		if u.effect != "helper":
			_upgrade_row(u)
	_section(tr("UI_SHOP_CREW"))
	_upgrade_row(GameData.get_upgrade("helper"))
	_section(tr("UI_SHOP_SPOTS"))
	var per_hour := Economy.spot_income_per_hour()
	if per_hour > 0:
		_list.add_child(_label(tr("UI_SPOTS_TOTAL").format({"amount": GameData.ar_digits(per_hour)}), 28, INK_SOFT))
	for s in GameData.spots:
		if Economy.owns_spot(s.id):
			_spot_row(s, true)
	var next := Economy.next_spot()
	if not next.is_empty():
		_spot_row(next, false)


func _section(text: String) -> void:
	var l := _label(text, 40, Color("9c4a2b"))
	_list.add_child(l)


func _upgrade_row(u: Dictionary) -> void:
	if u.is_empty():
		return
	var lv := Economy.level(u.id)
	var top := Economy.max_level(u.id)
	var cost := Economy.next_cost(u.id)
	var pips := ""
	for i in top:
		pips += "●" if i < lv else "○"
	var info := "%s   %s" % [pips, tr("UI_SHOP_LEVEL").format({"lv": GameData.ar_digits(lv), "max": GameData.ar_digits(top)})]
	_row(tr(u.name_key), tr(u.desc_key), info, cost, func() -> void:
		if Economy.buy_level(u.id):
			_refresh())


func _spot_row(s: Dictionary, owned: bool) -> void:
	var income := tr("UI_SPOT_INCOME").format({"amount": GameData.ar_digits(int(s.income_per_hour))})
	_row(tr(s.name_key), tr(s.desc_key), income, -2 if owned else int(s.cost), func() -> void:
		if Economy.buy_spot(s.id):
			_refresh())


## One card: name, what it does, a status line, and the price button (cost
## -1: maxed out, -2: already owned).
func _row(name: String, desc: String, info: String, cost: int, buy: Callable) -> void:
	var card := PanelContainer.new()
	card.add_theme_stylebox_override("panel", _box(CARD, LINE, 18, 2, 18))
	_list.add_child(card)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 18)
	card.add_child(row)
	var text := VBoxContainer.new()
	text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	text.add_theme_constant_override("separation", 2)
	row.add_child(text)
	text.add_child(_label(name, 38, INK))
	var d := _label(desc, 26, INK_SOFT)
	d.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	text.add_child(d)
	text.add_child(_label(info, 26, Color("b6892f")))
	var b: Button
	if cost == -1:
		b = _button(tr("UI_SHOP_MAXED"), BUY_OFF)
		b.disabled = true
	elif cost == -2:
		b = _button(tr("UI_SHOP_OWNED"), BUY_OFF)
		b.disabled = true
	else:
		var can := Economy.can_afford(cost)
		b = _button("%s %s" % [GameData.ar_digits(cost), tr("UI_CURRENCY")], BUY if can else BUY_OFF)
		b.disabled = not can
		b.pressed.connect(buy)
	b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(b)


func _label(text: String, size: int, col: Color) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", col)
	return l


func _button(text: String, col: Color) -> Button:
	var b := Button.new()
	b.text = text
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = Vector2(230, 96)
	b.add_theme_font_size_override("font_size", 34)
	for state in ["normal", "hover", "pressed", "disabled"]:
		var c: Color = col.darkened(0.15) if state == "pressed" else col
		b.add_theme_stylebox_override(state, _box(c, c.darkened(0.25), 16, 2, 12))
	for state in ["font_color", "font_hover_color", "font_pressed_color", "font_disabled_color"]:
		b.add_theme_color_override(state, Color("fffaf0"))
	return b


static func _box(bg: Color, border: Color, radius: int, border_w: int, margin: int) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = border
	s.set_border_width_all(border_w)
	s.set_corner_radius_all(radius)
	s.content_margin_left = margin
	s.content_margin_right = margin
	s.content_margin_top = margin * 0.6
	s.content_margin_bottom = margin * 0.6
	return s
