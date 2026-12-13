extends Node
## Read-only game content loaded from data/*.json (the menu, the upgrades
## and the helper, the new spots, sugar grades). Designers edit the JSON;
## scripts look things up here by id.

const MENU_PATH := "res://data/menu_items.json"
const UPGRADES_PATH := "res://data/upgrades.json"
const SPOTS_PATH := "res://data/spots.json"
const SUGAR_PATH := "res://data/sugar_grades.json"
const LOCALE := "ar_EG"
## Seconds a drink takes at the start, before the burner upgrade and the
## drink's own "make" factor.
const BASE_MAKE_SEC := 4.0

var menu_items: Dictionary = {}   # id -> item dict
## Upgrades in shop order: [{id, name_key, desc_key, effect, step, costs, ...}].
var upgrades: Array = []
## Spots to expand to, in the order they open: [{id, name_key, cost, income_per_hour}].
var spots: Array = []
## Sugar grades from least to most sweet: [{id, name_key}].
var sugar_grades: Array = []


func _ready() -> void:
	# Arabic is the base language; force it so devices set to English still
	# show the game in Ammiya. The English toggle comes later.
	TranslationServer.set_locale(LOCALE)
	for item in _load_list(MENU_PATH, "menu_items"):
		menu_items[item.id] = item
	upgrades = _load_list(UPGRADES_PATH, "upgrades")
	spots = _load_list(SPOTS_PATH, "spots")
	sugar_grades = _load_list(SUGAR_PATH, "sugar_grades")


func get_menu_item(id: String) -> Dictionary:
	return menu_items.get(id, {})


func get_upgrade(id: String) -> Dictionary:
	for u in upgrades:
		if u.id == id:
			return u
	return {}


func get_spot(id: String) -> Dictionary:
	for s in spots:
		if s.id == id:
			return s
	return {}


## A random drink from the menu, not repeating avoid_id when there's a choice.
func pick_order(rng: RandomNumberGenerator, avoid_id := "") -> String:
	var pool: Array = menu_items.keys()
	if pool.size() > 1:
		pool.erase(avoid_id)
	return pool[rng.randi() % pool.size()] if not pool.is_empty() else ""


## A random sugar grade the drink can be ordered with ("" if it has none).
func pick_sugar(item_id: String, rng: RandomNumberGenerator) -> String:
	var grades: Array = get_menu_item(item_id).get("sugar", [])
	return grades[rng.randi() % grades.size()] if not grades.is_empty() else ""


func sugar_name(grade: String) -> String:
	for g in sugar_grades:
		if g.id == grade:
			return tr(g.name_key)
	return ""


## The drink's name with its sugar grade ("شاي كشري مظبوط").
func order_name(item_id: String, sugar := "") -> String:
	var text := tr(get_menu_item(item_id).get("name_key", item_id))
	return text if sugar.is_empty() else "%s %s" % [text, sugar_name(sugar)]


## Seconds this drink takes before the helper's own speed.
func make_seconds(item_id: String) -> float:
	return BASE_MAKE_SEC * float(get_menu_item(item_id).get("make", 1.0)) * Economy.make_time_factor()


## What the customer pays, before the speed bonus.
func price_for(item_id: String) -> float:
	return float(get_menu_item(item_id).get("price_egp", 0)) * Economy.earnings_factor()


## Formats an integer with Arabic-Indic digits (٠١٢٣٤٥٦٧٨٩).
static func ar_digits(value: int) -> String:
	const DIGITS := "٠١٢٣٤٥٦٧٨٩"
	var out := ""
	for ch in str(value):
		out += DIGITS[int(ch)] if ch >= "0" and ch <= "9" else ch
	return out


func _load_list(path: String, key: String) -> Array:
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		push_error("GameData: cannot open %s (%s)" % [path, error_string(FileAccess.get_open_error())])
		return []
	var parsed = JSON.parse_string(file.get_as_text())
	if typeof(parsed) != TYPE_DICTIONARY or not parsed.has(key):
		push_error("GameData: %s is missing top-level key '%s'" % [path, key])
		return []
	return parsed[key]
