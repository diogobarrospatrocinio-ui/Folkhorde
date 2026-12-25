class_name ReplayPreview
extends PanelContainer
## The replay of the best moment on the result screen: a small window with its own 3D world,
## in slow motion, over and over ("+73!" pops up at the peak).

const VIEW_SIZE: Vector2 = Vector2(608.0, 342.0)
const POP_SECONDS: float = 1.5

var stage: ReplayStage
var viewport: SubViewport

var _pop: Label
var _pop_tween: Tween


func _init() -> void:
	var border: StyleBoxFlat = UiStyle.panel_style(Color(1.0, 0.82, 0.32))
	border.set_content_margin_all(6)
	add_theme_stylebox_override(&"panel", border)
	size_flags_vertical = Control.SIZE_SHRINK_CENTER


func open(clip: ReplayClip, config: ReplayConfig, arena: Arena, guardian: Guardian, juice: JuiceConfig) -> void:
	var holder: SubViewportContainer = SubViewportContainer.new()
	holder.stretch = true
	holder.custom_minimum_size = VIEW_SIZE
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(holder)
	viewport = SubViewport.new()
	viewport.name = "ReplayView"
	viewport.world_3d = World3D.new()
	viewport.msaa_3d = get_viewport().msaa_3d
	viewport.handle_input_locally = false
	viewport.gui_disable_input = true
	holder.add_child(viewport)
	stage = ReplayStage.new()
	stage.name = "Stage"
	viewport.add_child(stage)
	stage.setup(clip, config, arena, guardian, juice)
	stage.peaked.connect(_on_peak)
	var over: Control = Control.new()
	over.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(over)
	var caption: Label = UiStyle.label(tr(&"END_BEST_MOMENT") % clip.wave, 28, Color(1.0, 0.95, 0.8))
	caption.position = Vector2(16.0, 8.0)
	over.add_child(caption)
	_pop = UiStyle.label("+%d!" % clip.shown_count(), 110, Color(1.0, 0.85, 0.35))
	_pop.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_pop.size = Vector2(VIEW_SIZE.x, 150.0)
	_pop.position = Vector2(0.0, 46.0)
	_pop.pivot_offset = _pop.size * 0.5
	_pop.modulate.a = 0.0
	over.add_child(_pop)


## Stops on the peak for the pictures of the Card da Partida, or goes on.
func hold_peak(on: bool) -> void:
	stage.playing = not on
	if on:
		stage.time = minf(stage.clip.peak_time() + stage.config.still_after_peak, stage.clip.seconds())
		stage.show_time(stage.time)


func _on_peak() -> void:
	if stage.clip.shown_count() <= 0:
		return
	if _pop_tween != null:
		_pop_tween.kill()
	_pop.modulate.a = 1.0
	_pop.scale = Vector2.ONE * 0.3
	_pop_tween = create_tween()
	_pop_tween.set_ignore_time_scale(true)
	_pop_tween.tween_property(_pop, ^"scale", Vector2.ONE, 0.28).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_pop_tween.tween_interval(POP_SECONDS)
	_pop_tween.tween_property(_pop, ^"modulate:a", 0.0, 0.5)
