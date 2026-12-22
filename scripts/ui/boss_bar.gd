class_name BossBar
extends CanvasLayer
## The boss's name and hp bar at the top of the screen while it fights, below the Legion
## Force block of the HUD (level, XP bar and Fury label included).

const TOP: float = 214.0
const STATUS_SECONDS: float = 0.25

var boss: Boss

var _box: VBoxContainer
var _name: Label
var _bar: ProgressBar
var _status: Label
var _status_timer: float = 0.0


func _ready() -> void:
	_box = VBoxContainer.new()
	_box.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	_box.offset_left = -360.0
	_box.offset_right = 360.0
	_box.offset_top = TOP
	_box.offset_bottom = TOP + 74.0
	_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_box)
	_name = UiStyle.label("", 30, Color(1.0, 0.45, 0.35))
	_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_box.add_child(_name)
	_bar = ProgressBar.new()
	_bar.custom_minimum_size = Vector2(720.0, 22.0)
	_bar.show_percentage = false
	_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var fill: StyleBoxFlat = StyleBoxFlat.new()
	fill.bg_color = Color(0.85, 0.2, 0.15)
	var back: StyleBoxFlat = StyleBoxFlat.new()
	back.bg_color = Color(0.1, 0.03, 0.05, 0.85)
	_bar.add_theme_stylebox_override(&"fill", fill)
	_bar.add_theme_stylebox_override(&"background", back)
	_box.add_child(_bar)
	_status = UiStyle.label("", 27, Color(0.95, 0.8, 1.0))
	_status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_box.add_child(_status)
	_box.visible = false


func show_boss(value: Boss) -> void:
	boss = value
	_name.text = tr(boss.data.name_key) if boss != null and boss.data != null else ""


func _process(delta: float) -> void:
	var shown: bool = boss != null and is_instance_valid(boss) and boss.is_hostile()
	_box.visible = shown
	if shown:
		_bar.max_value = boss.max_hp
		_bar.value = boss.hp
		_status_timer -= delta
		if _status_timer <= 0.0:
			_status_timer = STATUS_SECONDS
			_status.text = boss.status_text()
		_name.modulate = Color(1.0, 0.6, 0.5) if boss.fury else Color.WHITE


func bar_rect() -> Rect2:
	return _box.get_global_rect()


func is_bar_visible() -> bool:
	return _box.visible
