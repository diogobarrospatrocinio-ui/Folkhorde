class_name SockStats
extends Control
## The four numbers every sock has, always in the same places: life, speed, weapons and the crew
## it starts with. When another sock is chosen, the ones that change blink once, green or red.

const ICONS: Array[Texture2D] = [
	preload("res://assets/ui/fabric/vida_coracao.png"), null, null, preload("res://assets/ui/fabric/icone_sapo.png")]
const NAMES: Array[StringName] = [&"SOCK_STAT_LIFE", &"SOCK_STAT_SPEED", &"SOCK_STAT_WEAPONS", &"SOCK_STAT_CREW"]
const PLACES: Array[float] = [0.0, 138.0, 288.0, 454.0]
const WIDTH: float = 126.0
const ICON: float = 44.0
const NAME_SIZE: int = 25
const VALUE_SIZE: int = 36
const BLINK_SECONDS: float = 0.9
const PINCUSHION: WeaponData = preload("res://data/weapons/alfineteiro.tres")

var _values: Array[Label] = []
var _numbers: PackedFloat32Array = PackedFloat32Array()
var _blink: Tween


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	for k: int in NAMES.size():
		var picture: Texture2D = ICONS[k]
		if k == 1:
			picture = StatText.icon_of(StatModifierData.Stat.GUARDIAN_SPEED)
		elif k == 2:
			picture = PINCUSHION.icon
		Fabric.put(self, Fabric.image(picture, ICON), Rect2(PLACES[k], 12.0, ICON, ICON))
		var title: Label = Fabric.ink_label("", NAME_SIZE, Fabric.THREAD)
		title.name = "Name%d" % (k + 1)
		Fabric.put(self, title, Rect2(PLACES[k] + ICON + 8.0, 0.0, WIDTH - ICON - 8.0, 30.0))
		var value: Label = Fabric.ink_label("", VALUE_SIZE, Fabric.CREAM)
		value.name = "Value%d" % (k + 1)
		Fabric.put(self, value, Rect2(PLACES[k] + ICON + 8.0, 27.0, WIDTH - ICON - 8.0, 44.0))
		_values.append(value)


static func numbers_of(sock: GuardianData) -> PackedFloat32Array:
	return PackedFloat32Array([sock.max_hp, sock.walk_speed, float(sock.weapon_slots), float(sock.crew_start)])


## The text of a value (tests).
func value_text(k: int) -> String:
	return _values[k].text


func show_sock(sock: GuardianData) -> void:
	var before: PackedFloat32Array = _numbers
	_numbers = numbers_of(sock)
	if _blink != null:
		_blink.kill()
		_blink = null
	for k: int in _values.size():
		var title: Label = get_node("Name%d" % (k + 1)) as Label
		Fabric.fill_label(title, tr(NAMES[k]), NAME_SIZE, 24, title.size)
		_values[k].text = RuleText.number(_numbers[k])
		_values[k].add_theme_color_override(&"font_color", Fabric.CREAM)
		if before.is_empty() or is_equal_approx(before[k], _numbers[k]) or not is_inside_tree():
			continue
		if _blink == null:
			_blink = create_tween().set_parallel(true)
		var color: Color = UiStyle.MOSS if _numbers[k] > before[k] else ShopCard.SALMON
		_blink.tween_method(_paint.bind(k, color), 0.0, 1.0, BLINK_SECONDS)


## Lit at once, and slowly back to cream.
func _paint(share: float, k: int, color: Color) -> void:
	_values[k].add_theme_color_override(&"font_color", color.lerp(Fabric.CREAM, smoothstep(0.45, 1.0, share)))
