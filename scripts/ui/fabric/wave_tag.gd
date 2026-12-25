class_name WaveTag
extends HudPiece
## The linen tag that hangs from the tape: the wave and its time. In the last seconds it turns red
## and jumps once a second. In front of a boss (and in the endless wave) it shows only the wave.

const URGENT_SECONDS: int = 5
const LEFT_MIDDLE: float = 62.0
const RIGHT_MIDDLE: float = 171.0

var caption: String = ""
var wave: int = 0
## Whole seconds left; negative = no clock.
var seconds: int = -1


func _init() -> void:
	super()
	size = Fabric.WAVE.get_size() * Fabric.SCALE


func show_wave(word: String, number: int, left: int) -> void:
	if word == caption and number == wave and left == seconds:
		return
	var ticked: bool = left != seconds and number == wave
	caption = word
	wave = number
	seconds = left
	queue_redraw()
	if ticked and is_urgent():
		hop(0.1)


func is_urgent() -> bool:
	return seconds >= 0 and seconds <= URGENT_SECONDS


func time_text() -> String:
	return RunStats.format_time(float(seconds)) if seconds >= 0 else ""


func _draw() -> void:
	draw_texture_rect(Fabric.WAVE_URGENT if is_urgent() else Fabric.WAVE, Rect2(Vector2.ZERO, size), false)
	if seconds < 0:
		Fabric.write_centered(self, caption, Vector2(LEFT_MIDDLE, 72.0), 25, Fabric.BROWN, 76.0, 0.0)
		Fabric.write_centered(self, str(wave), Vector2(RIGHT_MIDDLE, 72.0), 52, Fabric.INK, 116.0, 0.0)
		return
	Fabric.write_centered(self, caption, Vector2(LEFT_MIDDLE, 58.0), 23, Fabric.BROWN, 76.0, 0.0)
	Fabric.write_centered(self, str(wave), Vector2(LEFT_MIDDLE, 83.0), 32, Fabric.INK, 76.0, 0.0)
	Fabric.write_centered(self, time_text(), Vector2(RIGHT_MIDDLE, 72.0), 50, Fabric.DANGER if is_urgent() else Fabric.INK, 118.0, 0.0)
