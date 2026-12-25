class_name StatsPanel
extends Panel
## The attributes in sight in the shop: the four most useful for the sock of the run. With an
## offer selected, the ones it changes show before and after; one that is not of the four takes
## the place of another meanwhile. Below them, the latest Achados and "Ver tudo", which opens the
## 14 attributes and everything else (StatsSheet).

signal relic_pressed(relic: RelicData)
## "Ver tudo" was pressed.
signal all_asked()

const SIZE: Vector2 = Vector2(622.0, 273.0)
const PLATES: int = 4
const FINDS: int = 5
const FIND_SIZE: Vector2 = Vector2(88.0, 88.0)
const FIND_ICON: float = 66.0
const EDGE: float = 14.0

## Main fills these three.
var bases: Dictionary = {}
var limits: Dictionary = {}
var main_stats: Array[StatModifierData.Stat] = []
## The sheet over the shop (null outside of it).
var sheet: StatsSheet
var rarity_color: Callable = func(_rarity: int) -> Color: return Fabric.THREAD

var _plates: Array[StatPlate] = []
var _finds: Control
var _all: Button
var _offer: ShopOffer
var _build: RunBuild


func _ready() -> void:
	add_theme_stylebox_override(&"panel", Fabric.quiet_panel())
	custom_minimum_size = SIZE
	for k: int in PLATES:
		var plate: StatPlate = StatPlate.new()
		plate.pressed.connect(func() -> void: press_stat(plate.stat))
		_plates.append(plate)
		Fabric.put(self, plate, Rect2(Vector2(EDGE + 4.0 + float(k % 2) * (StatPlate.SIZE.x + 6.0), EDGE + float(k >> 1) * (StatPlate.SIZE.y + 8.0)), StatPlate.SIZE))
	_finds = Control.new()
	_finds.name = "Finds"
	_finds.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_finds)
	_finds.position = Vector2(EDGE - 4.0, SIZE.y - FIND_SIZE.y - 9.0)
	_all = Fabric.cloth_button(UiStyle.button_key(&"SHOP_SEE_ALL", 28, Vector2.ZERO), Fabric.PAPER, 8.0)
	_all.name = "SeeAll"
	_all.pressed.connect(press_more)
	var left: float = EDGE + float(FINDS) * FIND_SIZE.x
	Fabric.put(self, _all, Rect2(left, SIZE.y - FIND_SIZE.y - 9.0, SIZE.x - left - EDGE, FIND_SIZE.y))


## Opens everything.
func press_more() -> void:
	all_asked.emit()


func press_stat(stat: StatModifierData.Stat) -> void:
	press_more()
	if sheet != null and sheet.visible:
		sheet.press_stat(stat)


## Shows the attributes now, or before and after taking [param offer].
func show_stats(offer: ShopOffer = null, build: RunBuild = null) -> void:
	_offer = offer
	_build = build
	if sheet != null and sheet.grid != null:
		sheet.grid.bases = bases
		sheet.grid.limits = limits
		sheet.grid.main_stats = main_stats
	var seen: Array[StatModifierData.Stat] = shown()
	for k: int in _plates.size():
		_plates[k].visible = k < seen.size()
		if k >= seen.size():
			continue
		var stat: StatModifierData.Stat = seen[k]
		var now: float = _now(stat)
		var then: float = _next(stat)
		var changes: bool = not is_equal_approx(now, then)
		_plates[k].show_stat(stat, _text(stat, now), UiStyle.RED.lightened(0.25) if not StatText.is_good(stat, now) and not is_zero_approx(now) else Fabric.CREAM,
			_text(stat, then) if changes else "", UiStyle.MOSS if StatText.is_good(stat, then - now) else UiStyle.RED.lightened(0.25))
	_fill_finds()
	if sheet != null and sheet.visible:
		sheet.show_stats(offer, build)


## What is in sight: the four of the sock, with the ones that change in the place of the last
## ones that stay the same.
func shown() -> Array[StatModifierData.Stat]:
	var alone: bool = _build != null and _build.no_allies
	var out: Array[StatModifierData.Stat] = []
	for stat: StatModifierData.Stat in main_stats + StatText.ATTRIBUTES:
		if out.size() < PLATES and not out.has(stat) and not (alone and StatModifierData.HORDE_STATS.has(stat)):
			out.append(stat)
	for stat: StatModifierData.Stat in changed():
		if out.has(stat):
			continue
		for k: int in range(PLATES - 1, -1, -1):
			if is_equal_approx(_now(out[k]), _next(out[k])):
				out[k] = stat
				break
	return out


## Attributes that the offer selected changes.
func changed() -> Array[StatModifierData.Stat]:
	var alone: bool = _build != null and _build.no_allies
	var out: Array[StatModifierData.Stat] = []
	for stat: StatModifierData.Stat in StatText.ATTRIBUTES:
		if not is_equal_approx(_now(stat), _next(stat)) and not (alone and StatModifierData.HORDE_STATS.has(stat)):
			out.append(stat)
	return out


func _now(stat: StatModifierData.Stat) -> float:
	return StatsGrid.limited(stat, GameState.stats.lasting(stat), bases, limits)


func _next(stat: StatModifierData.Stat) -> float:
	return StatsGrid.limited(stat, StatsGrid.value_after(stat, _offer, _build), bases, limits)


func _text(stat: StatModifierData.Stat, value: float) -> String:
	return StatText.text_of(stat, value, bases.get(stat, 0.0) as float)


## The latest Achados, and how many more there are.
func _fill_finds() -> void:
	ShopScreen._clear(_finds)
	if _build == null:
		return
	var count: int = _build.relics.size()
	if count == 0:
		var none: Label = UiStyle.label(tr(&"SHOP_NO_FINDS"), 24, Fabric.THREAD)
		none.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		Fabric.put(_finds, none, Rect2(14.0, 0.0, 400.0, FIND_SIZE.y))
		return
	var seen: int = count if count <= FINDS else FINDS - 1
	for k: int in seen:
		var relic: RelicData = _build.relics[count - 1 - k]
		var b: Button = _find_button(relic.icon, relic.rarity, _build.relic_count(relic.id))
		b.name = "Relic%d" % (count - k)
		b.pressed.connect(relic_pressed.emit.bind(relic))
		_place_find(b, k)
	if count > seen:
		var more: Button = _find_button(null, 0, 1)
		more.name = "MoreFinds"
		var words: Label = UiStyle.label("+%d" % (count - seen), 30, UiStyle.GOLD)
		words.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		words.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		Fabric.put(more, words, Rect2(Vector2.ZERO, FIND_SIZE))
		more.pressed.connect(press_more)
		_place_find(more, seen)


func _place_find(b: Button, place: int) -> void:
	Fabric.put(_finds, b, Rect2(Vector2(float(place) * FIND_SIZE.x, 0.0), FIND_SIZE))


func _find_button(picture: Texture2D, rarity: int, copies: int) -> Button:
	return StatsSheet.item_button(picture, rarity_color.call(rarity) as Color, rarity, copies, FIND_SIZE, FIND_ICON)


## "Alfaiataria 1 › 2/3".
static func count_text(build: RunBuild, family: WeaponFamilyData, chosen: WeaponOffer) -> String:
	var now: int = WeaponFamilies.kinds(build, family.id)
	var mine: bool = chosen != null and chosen.weapon.family == family.id
	var then: int = _then(build, family, chosen) if mine else now
	var text: String = "%s %s/%d" % [TranslationServer.translate(family.name_key), str(now) if then == now else "%d › %d" % [now, then], WeaponFamilyData.TOP]
	return StatText.paint(text, family.color if now > 0 or mine else UiStyle.MUTED)


## What two and three weapons of the family give, the one reached now in gold.
static func gains(build: RunBuild, family: WeaponFamilyData, chosen: WeaponOffer) -> PackedStringArray:
	var out: PackedStringArray = PackedStringArray()
	for count: int in [2, 3]:
		var parts: PackedStringArray = PackedStringArray()
		for line: EffectLine in EffectLine.of_all(family.modifiers_for(count)):
			parts.append(line.plain())
		out.append(StatText.paint("%d: %s" % [count, ", ".join(parts)],
			UiStyle.GOLD if mini(_then(build, family, chosen), WeaponFamilyData.TOP) == count else UiStyle.MUTED))
	return out


static func _then(build: RunBuild, family: WeaponFamilyData, chosen: WeaponOffer) -> int:
	return WeaponFamilies.kinds(build, family.id, chosen.weapon if chosen != null and (build == null or build.has_weapon_room()) else null)


## The value of an attribute as it is written, also of one that is not in sight (tests).
func line_text(stat: StatModifierData.Stat) -> String:
	var now: String = _text(stat, _now(stat))
	var then: String = _text(stat, _next(stat))
	return now if now == then else "%s › %s" % [now, then]
