class_name StatPlate
extends Button
## One attribute in sight in the shop: its picture, its name and the value now; with an offer
## selected that changes it, before and after (green = better, red = worse).

const SIZE: Vector2 = Vector2(290.0, 70.0)
const ICON: float = 46.0
const VALUE_SIZE: int = 30
const LEFT: float = 68.0
const ARROW: float = 24.0

var stat: StatModifierData.Stat = StatModifierData.Stat.WEAPON_DAMAGE
var before: String = ""
## Empty = it does not change.
var after: String = ""

var _name: Label
var _icon: TextureRect
var _before_color: Color = Fabric.CREAM
var _after_color: Color = UiStyle.MOSS


func _init() -> void:
	custom_minimum_size = SIZE
	size = SIZE
	UiStyle.follow_focus(self)
	_icon = Fabric.image(null, ICON)
	Fabric.put(self, _icon, Rect2(14.0, (SIZE.y - ICON) * 0.5, ICON, ICON))
	_name = UiStyle.label("", 24, Fabric.THREAD)
	_name.add_theme_constant_override(&"outline_size", 0)
	Fabric.put(self, _name, Rect2(LEFT, 3.0, SIZE.x - LEFT - 8.0, 30.0))


func show_stat(what: StatModifierData.Stat, now: String, now_color: Color, then: String, then_color: Color) -> void:
	stat = what
	name = "Main_%s" % (StatModifierData.Stat.find_key(stat) as String)
	before = now
	after = then
	_before_color = now_color
	_after_color = then_color
	_icon.texture = StatText.icon_of(stat)
	var title: String = StatText.tag_of(stat)
	_name.add_theme_font_size_override(&"font_size", Fabric.font_size_for(title, 24, SIZE.x - LEFT - 8.0))
	_name.text = title
	Fabric.plate_button(self)
	if after != "":
		var ring: StitchBox = get_theme_stylebox(&"normal") as StitchBox
		ring.halo = Fabric.THREAD
	queue_redraw()


func _draw() -> void:
	var room: float = SIZE.x - LEFT - 12.0
	var wide: float = Fabric.width_of(before, VALUE_SIZE)
	if after != "":
		wide += ARROW + 20.0 + Fabric.width_of(after, VALUE_SIZE)
	var font: int = VALUE_SIZE if wide <= room else maxi(floori(float(VALUE_SIZE) * room / wide), 8)
	var at: Vector2 = Vector2(LEFT, 48.0)
	Fabric.write(self, before, at, font, _before_color, 0.0)
	if after == "":
		return
	at.x += Fabric.width_of(before, font) + 10.0
	var tip: Vector2 = at + Vector2(ARROW, 1.0)
	draw_line(at + Vector2(0.0, 1.0), tip, Fabric.THREAD, 3.0, true)
	draw_polyline(PackedVector2Array([tip + Vector2(-8.0, -7.0), tip, tip + Vector2(-8.0, 7.0)]), Fabric.THREAD, 3.0, true)
	Fabric.write(self, after, Vector2(tip.x + 10.0, at.y), font, _after_color, 0.0)
