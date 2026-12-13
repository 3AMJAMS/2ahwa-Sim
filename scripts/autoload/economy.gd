extends Node
## Persistent player economy. Owns the live SaveData and writes it back:
## at day end, after a purchase, and when the app is paused/closed
## (Android can kill a backgrounded app without warning).
##
## The tycoon side lives here too: upgrade levels and what they do (drinks
## made faster, worth more, customers coming quicker and waiting longer,
## more takings after dark), the helper, and the spots bought elsewhere that
## pay in every game hour.

signal currency_changed(new_amount: int)
## An upgrade (or the helper) went up a level, or a spot was bought.
signal upgraded(id: String, level: int)
signal day_advanced(day_number: int)

var data: SaveData
## Today's orders and spot income (not saved; shown on the dawn receipt).
var served_today := 0
var failed_today := 0
var spot_income_today := 0
## Everything that came in today (sales and spots), before any spending.
var earned_today := 0

var currency_egp: int:
	get: return data.currency_egp
var day_number: int:
	get: return data.day_number


func _ready() -> void:
	data = SaveSystem.load_save()


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_PAUSED or what == NOTIFICATION_WM_CLOSE_REQUEST:
		save()


func add_tips(amount: int) -> void:
	if amount <= 0:
		return
	data.currency_egp += amount
	earned_today += amount
	currency_changed.emit(data.currency_egp)


func can_afford(cost: int) -> bool:
	return cost >= 0 and data.currency_egp >= cost


# --- Upgrades ---------------------------------------------------------------

## Level bought of an upgrade this build knows (0 for none or unknown ids).
func level(id: String) -> int:
	var u := GameData.get_upgrade(id)
	if u.is_empty():
		return 0
	return clampi(int(data.upgrade_levels.get(id, 0)), 0, (u.costs as Array).size())


func max_level(id: String) -> int:
	return (GameData.get_upgrade(id).get("costs", []) as Array).size()


## Price of the next level, or -1 when it's maxed (or unknown).
func next_cost(id: String) -> int:
	var costs: Array = GameData.get_upgrade(id).get("costs", [])
	var lv := level(id)
	return int(costs[lv]) if lv < costs.size() else -1


func buy_level(id: String) -> bool:
	var cost := next_cost(id)
	if not can_afford(cost):
		return false
	data.currency_egp -= cost
	data.upgrade_levels[id] = level(id) + 1
	currency_changed.emit(data.currency_egp)
	upgraded.emit(id, level(id))
	save()
	return true


func _step(id: String) -> float:
	return float(GameData.get_upgrade(id).get("step", 0.0))


## Multiplies how long a drink takes (the burner).
func make_time_factor() -> float:
	return pow(1.0 - _step("burner"), level("burner"))


## Multiplies what a drink earns (better tea; the lights after dark).
func earnings_factor() -> float:
	var f := 1.0 + _step("tea") * level("tea")
	return f * (1.0 + _step("lights") * level("lights") * DayClock.darkness())


## Multiplies the gap between customers (the sign).
func arrival_factor() -> float:
	return pow(1.0 - _step("sign"), level("sign"))


## Multiplies how long customers wait (the chairs).
func patience_factor() -> float:
	return 1.0 + _step("chairs") * level("chairs")


func has_helper() -> bool:
	return level("helper") > 0


## Seconds the helper takes to notice a new order.
func helper_reaction() -> float:
	var r: Array = GameData.get_upgrade("helper").get("reaction_sec", [3.0])
	return float(r[clampi(level("helper") - 1, 0, r.size() - 1)])


## Multiplies how long a drink takes when the helper makes it.
func helper_speed() -> float:
	var s: Array = GameData.get_upgrade("helper").get("speed", [1.0])
	return float(s[clampi(level("helper") - 1, 0, s.size() - 1)])


# --- Spots ------------------------------------------------------------------

func owns_spot(id: String) -> bool:
	return id in data.spots_owned and not GameData.get_spot(id).is_empty()


## The next spot that can be bought (spots open in order), or {} when all are.
func next_spot() -> Dictionary:
	for s in GameData.spots:
		if not owns_spot(s.id):
			return s
	return {}


func buy_spot(id: String) -> bool:
	var s := next_spot()
	if s.is_empty() or s.id != id or not can_afford(int(s.cost)):
		return false
	data.currency_egp -= int(s.cost)
	data.spots_owned.append(id)
	currency_changed.emit(data.currency_egp)
	upgraded.emit(id, 1)
	save()
	return true


## What the spots bring in every game hour.
func spot_income_per_hour() -> int:
	var total := 0
	for s in GameData.spots:
		if owns_spot(s.id):
			total += int(s.income_per_hour)
	return total


## Called on the hour while the stand is open.
func collect_spot_income() -> int:
	var amount := spot_income_per_hour()
	if amount > 0:
		spot_income_today += amount
		add_tips(amount)
	return amount


# --- The day ----------------------------------------------------------------

func record_order(served: bool) -> void:
	if served:
		served_today += 1
	else:
		failed_today += 1


func end_day() -> void:
	served_today = 0
	failed_today = 0
	spot_income_today = 0
	earned_today = 0
	data.day_number += 1
	day_advanced.emit(data.day_number)
	save()


func save() -> void:
	if data:
		SaveSystem.save(data)


## Debug helper: wipe progress.
func reset() -> void:
	SaveSystem.delete_save()
	data = SaveData.new()
	currency_changed.emit(data.currency_egp)
