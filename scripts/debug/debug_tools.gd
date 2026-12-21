class_name DebugTools
extends CanvasLayer
## Debug keys F1–F5 (CLAUDE.md section 13). Removed automatically in release builds.
## The overlay text is debug-only and intentionally not translated.

const OVERLAY_REFRESH_SECONDS: float = 0.25
const LUZ_PER_PRESS: int = 100

@onready var _panel: PanelContainer = $Panel
@onready var _label: Label = $Panel/Label

var _refresh_timer: float = 0.0
var _frame_time_accum: float = 0.0
var _frame_count: int = 0
var _frame_time_ms: float = 0.0


func _ready() -> void:
	if not OS.is_debug_build():
		queue_free()
		return
	_label.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	_refresh_overlay()


func _process(delta: float) -> void:
	_frame_time_accum += delta
	_frame_count += 1
	_refresh_timer -= delta
	if _refresh_timer <= 0.0:
		_refresh_timer = OVERLAY_REFRESH_SECONDS
		_frame_time_ms = (_frame_time_accum / maxf(float(_frame_count), 1.0)) * 1000.0
		_frame_time_accum = 0.0
		_frame_count = 0
		if _panel.visible:
			_refresh_overlay()


func _unhandled_input(event: InputEvent) -> void:
	var key: InputEventKey = event as InputEventKey
	if key == null or not key.pressed or key.echo:
		return
	if handle_debug_key(key.keycode):
		get_viewport().set_input_as_handled()


## Runs the action bound to a debug key. Returns true if the key was a debug key.
func handle_debug_key(keycode: Key) -> bool:
	match keycode:
		KEY_F1:
			_panel.visible = not _panel.visible
			if _panel.visible:
				_refresh_overlay()
		KEY_F2:
			print("[debug] F2: skip wave requested (WaveManager arrives in Etapa 4)")
			EventBus.debug_skip_wave_requested.emit()
		KEY_F3:
			GameState.add_luz(LUZ_PER_PRESS)
			print("[debug] F3: +%d Luz -> %d" % [LUZ_PER_PRESS, GameState.luz])
		KEY_F4:
			print("[debug] F4: spawn 100+100 (Etapa 2)")
		KEY_F5:
			GameState.set_guardian_invincible(not GameState.guardian_invincible)
			print("[debug] F5: invincible = %s" % GameState.guardian_invincible)
		_:
			return false
	_refresh_overlay()
	return true


func is_overlay_visible() -> bool:
	return _panel.visible


func overlay_text() -> String:
	return _label.text


func _refresh_overlay() -> void:
	var lines: PackedStringArray = PackedStringArray()
	lines.append("[DEBUG]  F1 overlay | F2 skip wave | F3 +100 Luz | F4 spawn | F5 invincible")
	lines.append("FPS: %d   frame: %.2f ms" % [Engine.get_frames_per_second(), _frame_time_ms])
	lines.append("Crowd sim: -- ms (Etapa 2)   Allies: 0   Enemies: 0")
	lines.append("Luz: %d   Invincible: %s" % [GameState.luz, "ON" if GameState.guardian_invincible else "off"])
	_label.text = "\n".join(lines)
