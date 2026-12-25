class_name WeaponsPanel
extends Panel
## "Minhas armas": the weapons in hand with their level and the damage of each per second. Two
## equal ones that can become one have a yellow ring, and the line below says so; one that
## combines with an offer has a green ring, like the offer. A weapon that was touched shows
## Combinar and Vender.

signal weapon_pressed(index: int)
signal combine_pressed()
signal sell_pressed()

const SIZE: Vector2 = Vector2(642.0, 273.0)
const EDGE: float = 20.0
const TOP: float = 52.0
const PLATE: Vector2 = Vector2(134.0, 104.0)
const NARROWEST: float = 88.0
const BUTTON_HEIGHT: float = 88.0
const TAG: Vector2 = Vector2(42.0, 34.0)
const PART_SIDE: float = 38.0

var buttons: Array[Button] = []

var _title: RichTextLabel
var _unit: Label
var _row: Control
var _notice: Label
var _combine: Button
var _sell: Button
var _why: Label


func _init() -> void:
	name = "Weapons"
	custom_minimum_size = SIZE
	size = SIZE
	add_theme_stylebox_override(&"panel", Fabric.quiet_panel())
	_title = UiStyle.rich(28, Fabric.CREAM)
	_title.name = "Title"
	_title.autowrap_mode = TextServer.AUTOWRAP_OFF
	Fabric.put(self, _title, Rect2(EDGE + 6.0, 13.0, SIZE.x - EDGE * 2.0 - 12.0, 34.0))
	_unit = UiStyle.label("", 24, Fabric.THREAD)
	_unit.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	Fabric.put(self, _unit, Rect2(SIZE.x - EDGE - 306.0, 15.0, 300.0, 30.0))
	_row = Control.new()
	_row.name = "Hands"
	_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_row)
	_row.position = Vector2(EDGE, TOP)
	_notice = UiStyle.label("", 26, UiStyle.GOLD)
	_notice.name = "Notice"
	Fabric.put(self, _notice, Rect2(EDGE + 6.0, SIZE.y - 52.0, SIZE.x - EDGE * 2.0 - 12.0, 34.0))
	var wide: float = (SIZE.x - EDGE * 2.0 - 14.0) * 0.5
	_combine = Fabric.cloth_button(UiStyle.button_key(&"SHOP_COMBINE", 30, Vector2.ZERO, &""), Fabric.YELLOW)
	_combine.name = "Combine"
	_combine.pressed.connect(combine_pressed.emit)
	Fabric.put(self, _combine, Rect2(EDGE, SIZE.y - BUTTON_HEIGHT - 14.0, wide, BUTTON_HEIGHT))
	_sell = Fabric.cloth_button(UiStyle.button("", 30, Vector2.ZERO, &""))
	_sell.name = "Sell"
	_sell.pressed.connect(sell_pressed.emit)
	Fabric.put(self, _sell, Rect2(EDGE + wide + 14.0, SIZE.y - BUTTON_HEIGHT - 14.0, wide, BUTTON_HEIGHT))
	_why = UiStyle.label("", 24, Fabric.THREAD)
	_why.name = "Why"
	_why.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_why.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	Fabric.put(self, _why, Rect2(EDGE + 6.0, SIZE.y - BUTTON_HEIGHT - 14.0, wide - 12.0, BUTTON_HEIGHT))


## Where the controller goes when a weapon was touched.
func main_button() -> Button:
	return _combine if _combine.visible else (_sell if not _sell.disabled else null)


func show_hands(shop: ShopSystem, picked: OwnedWeapon) -> void:
	var build: RunBuild = shop.build
	ShopScreen._clear(_row)
	buttons.clear()
	_title.text = "%s %s" % [tr(&"SHOP_MY_WEAPONS"), StatText.paint(tr(&"SHOP_HANDS") % [build.weapons.size(), build.weapon_slots], UiStyle.GOLD)]
	_unit.text = tr(&"SHOP_DPS_LONG")
	_unit.visible = picked == null
	var many: int = maxi(build.weapon_slots, build.weapons.size())
	var wide: float = SIZE.x - EDGE * 2.0
	var gap: float = 18.0 if many <= 4 else 10.0
	var plate: Vector2 = Vector2(clampf((wide - gap * float(many - 1)) / float(maxi(many, 1)), NARROWEST, PLATE.x), PLATE.y)
	var pair: OwnedWeapon = null
	for k: int in many:
		var place: Rect2 = Rect2(Vector2(float(k) * (plate.x + gap), 0.0), plate)
		if k >= build.weapons.size():
			var empty: Panel = Panel.new()
			empty.add_theme_stylebox_override(&"panel", Fabric.panel(UiStyle.EDGE, Fabric.FELT.darkened(0.4)))
			Fabric.put(_row, empty, place)
			continue
		var weapon: OwnedWeapon = build.weapons[k]
		if pair == null and build.can_combine(weapon):
			pair = weapon
		var b: Button = _plate(weapon, plate, _ring(shop, weapon), weapon == picked)
		b.name = "Hand%d" % (k + 1)
		b.pressed.connect(weapon_pressed.emit.bind(k))
		Fabric.put(_row, b, place)
		buttons.append(b)
		if picked == null:
			var power: Label = UiStyle.label(WeaponPower.text(weapon.data, weapon.level), 30, Fabric.CREAM)
			power.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			Fabric.put(_row, power, Rect2(place.position + Vector2(0.0, plate.y + 6.0), Vector2(plate.x, 38.0)))
	_notice.visible = picked == null
	var said: String = "" if pair == null else tr(&"SHOP_PAIR") % _named(pair)
	Fabric.fill_label(_notice, said, 26, ShopCard.SMALLEST, _notice.size)
	_show_buttons(shop, picked)


## What a ring means: green = an offer combines with it, yellow = with another one in hand.
static func _ring(shop: ShopSystem, weapon: OwnedWeapon) -> Color:
	if shop.build.can_combine(weapon):
		return Fabric.YELLOW
	for offer: ShopOffer in shop.offers:
		var sold: WeaponOffer = offer as WeaponOffer
		if sold != null and shop.build.twin_of(sold.weapon, sold.level) != null and weapon.data.id == sold.weapon.id and weapon.level == sold.level:
			return ShopCard.GREEN
	return Color.TRANSPARENT


static func _named(weapon: OwnedWeapon) -> String:
	return "%s %s" % [TranslationServer.translate(weapon.data.name_key), ShopScreen.roman(weapon.level)]


func _show_buttons(shop: ShopSystem, picked: OwnedWeapon) -> void:
	for part: Control in [_combine, _sell, _why] as Array[Control]:
		part.visible = false
	if picked == null:
		return
	_title.text = "%s  %s %s" % [_named(picked), StatText.paint(WeaponPower.text(picked.data, picked.level), UiStyle.GOLD), tr(&"SHOP_DPS")]
	_title.add_theme_font_size_override(&"normal_font_size", clampi(Fabric.font_size_for(_title.get_parsed_text(), 28, _title.size.x - 6.0), ShopCard.SMALLEST, 28))
	_combine.visible = shop.build.can_combine(picked)
	_sell.visible = true
	_sell.disabled = not shop.can_sell_weapon(picked)
	Fabric.sell_on(_sell, shop.sell_price_of(picked), 30)
	_why.visible = _sell.disabled and not _combine.visible
	_why.text = tr(&"SHOP_LAST_WEAPON")


func _plate(weapon: OwnedWeapon, plate: Vector2, ring: Color, picked: bool) -> Button:
	var b: Button = UiStyle.button("", 24, plate)
	Fabric.plate_button(b)
	if picked or ring.a > 0.0:
		for state: StringName in [&"normal", &"focus", &"hover", &"pressed"] as Array[StringName]:
			(b.get_theme_stylebox(state) as StitchBox).halo = ring if ring.a > 0.0 and not picked else Color.WHITE
	var side: float = minf(plate.x, plate.y) - 16.0
	var icon: TextureRect = Fabric.image(weapon.data.icon, side)
	Fabric.put(b, icon, Rect2((plate - Vector2(side, side)) * 0.5 + Vector2(0.0, 2.0), Vector2(side, side)))
	var tag: PanelContainer = PanelContainer.new()
	tag.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var box: StyleBoxFlat = UiStyle.flat(Fabric.YELLOW, 10)
	box.border_color = Fabric.INK
	box.set_border_width_all(3)
	tag.add_theme_stylebox_override(&"panel", box)
	var words: Label = Fabric.ink_label(ShopScreen.roman(weapon.level), 24)
	words.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	words.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	tag.add_child(words)
	Fabric.put(b, tag, Rect2(Vector2(-6.0, -6.0), TAG))
	if weapon.part != null:
		var patch: PartPatch = PartPatch.make(weapon.part.icon, PART_SIDE)
		Fabric.put(b, patch, Rect2(plate - Vector2(PART_SIDE, PART_SIDE) - Vector2(2.0, 2.0), Vector2(PART_SIDE, PART_SIDE)))
	return b
