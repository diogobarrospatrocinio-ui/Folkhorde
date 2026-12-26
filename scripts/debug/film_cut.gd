class_name FilmCut
extends Node
## Videos of a whole run without drawing all of it (--film, with --write-movie): only a few
## seconds of each wave, some shops and the end of the last fight are drawn, the rest of the run
## happens in the dark (--film=between: FilmCut.between). Each "[film] on/off frame=N" line gives the frames to keep, and the
## pieces are cut out of the movie with ffmpeg. The run itself is the same.

## Seconds of each wave: from this moment on, for this long.
const WAVE_FROM: float = 9.0
const WAVE_LONG: float = 8.0
## The first level-ups and these shops are shown whole.
const SHOPS: Array[int] = [1, 3, 6, 10]
## The last wave is shown from the start (the entrance of the Cuca), for this long.
const LAST_WAVE: int = 15
const LAST_LONG: float = 22.0
## The Cuca is shown again when she has this part of her life left.
const LAST_LIFE: float = 0.12

var main: Main
## --film=between: what happens between two waves (count, chests, shop, doors) is shown whole in the
## first ones, and only a short piece of each battle.
var between: bool = false
var _drawing: bool = true
var _cover: ColorRect
var _black_frames: int = 0
## From the last blows on the Cuca (or the end of the run) to the end, everything is drawn.
var _over: bool = false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	EventBus.run_ended.connect(func(_victory: bool, _stats: Dictionary) -> void: _over = true)
	# The frames in the dark are black: small and quick to write.
	var layer: CanvasLayer = CanvasLayer.new()
	layer.layer = 128
	add_child(layer)
	_cover = ColorRect.new()
	_cover.color = Color.BLACK
	_cover.set_anchors_preset(Control.PRESET_FULL_RECT)
	_cover.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_cover.visible = false
	layer.add_child(_cover)
	print("[film] on frame=%d" % Engine.get_process_frames())


func _process(_delta: float) -> void:
	var wanted: bool = _wanted()
	if wanted != _drawing:
		_drawing = wanted
		_cover.visible = not wanted
		_black_frames = 0
		RenderingServer.render_loop_enabled = true
		print("[film] %s frame=%d wave=%d" % ["on" if wanted else "off", Engine.get_process_frames(), GameState.wave])
	elif not wanted:
		_black_frames += 1
		if _black_frames == 3:
			RenderingServer.render_loop_enabled = false


func _wanted() -> bool:
	if _over:
		return true
	var wave: int = GameState.wave
	if between:
		if main.interlude.is_open() or main.shop.is_open or main.level_up.choosing:
			return wave <= 5
		return main.waves.time_in_wave >= WAVE_FROM and main.waves.time_in_wave < WAVE_FROM + 5.0
	if main.shop.is_open:
		return SHOPS.has(wave)
	if main.level_up.choosing:
		return wave <= 2
	var time: float = main.waves.time_in_wave
	if wave >= LAST_WAVE:
		var boss: Boss = main.boss
		_over = boss != null and is_instance_valid(boss) and boss.hp < boss.max_hp * LAST_LIFE
		return time < LAST_LONG or _over
	return time >= WAVE_FROM and time < WAVE_FROM + WAVE_LONG
