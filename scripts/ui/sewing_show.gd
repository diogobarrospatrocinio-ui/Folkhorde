class_name SewingShow
extends Control
## The sewing, on the whole screen: the two toys come together, a needle closes them with golden
## thread, the thread is pulled, a fright, and the Remendado opens its eyes under its name. About
## three and a half seconds, then it waits for a press. The first one of all is seen whole; from
## the second on, any press goes straight to the end. The holey sock sees her piece being sewn
## onto the weapon. Runs while the game is paused.

signal finished()

## The first sewing was already seen (option of the save).
const SEEN: String = "sewing_seen"
const MEET_SECONDS: float = 0.55
const SEW_SECONDS: float = 1.25
const PULL_SECONDS: float = 0.3
const SLEEP_SECONDS: float = 0.95
## In the middle of its sleep it gets a fright.
const FRIGHT_AT: float = 0.5
const STITCHES: int = 7
const TOY_SIDE: float = 330.0
const MODEL_PIXELS: int = 640
const THREAD_WIDTH: float = 9.0
const GOLD: Color = Color(1.0, 0.82, 0.3)
const RAY: Color = Color(1.0, 0.86, 0.45, 0.13)
const RAYS: int = 12

enum Step { MEET, SEW, PULL, SLEEP, AWAKE }

var step: Step = Step.MEET
var _time: float = 0.0
var _left: Texture2D
var _right: Texture2D
var _recipe: PatchworkData
var _part: WeaponPartData
var _can_skip: bool = false
var _stitches_heard: int = 0
var _flash: float = 0.0
var _portrait: ModelPortrait
var _picture: TextureRect
var _words: VBoxContainer
var _next: Button


func _init() -> void:
	visible = false


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS


## The two toys of [param recipe] become its Remendado, now at [param level].
func play(recipe: PatchworkData, level: int) -> void:
	_recipe = recipe
	_part = null
	_begin(recipe.toy_a.hud_icon, recipe.toy_b.hud_icon)
	_portrait = ModelPortrait.create(recipe.mesh, recipe.material, Vector2i(MODEL_PIXELS, MODEL_PIXELS), recipe.rig, 1.45)
	_portrait.sways = true
	_portrait.hold(&"asleep", 1.0)
	add_child(_portrait)
	_picture.texture = _portrait.get_texture()
	_write(recipe.name_key, tr(&"SEW_LEVEL") % level, SewingTable._rules(recipe, level))


## The piece of a toy goes onto a weapon.
func play_part(weapon: OwnedWeapon, part: WeaponPartData) -> void:
	_recipe = null
	_part = part
	_begin(part.icon, weapon.data.icon)
	_picture.texture = weapon.data.icon
	var patch: PartPatch = PartPatch.make(part.icon, 190.0)
	patch.position = Vector2(TOY_SIDE * 1.1, -20.0)
	_picture.add_child(patch)
	_write(part.name_key, tr(weapon.data.name_key), part.rule_text())


func _begin(left: Texture2D, right: Texture2D) -> void:
	for old: Node in get_children():
		remove_child(old)
		old.queue_free()
	_portrait = null
	_left = left
	_right = right
	step = Step.MEET
	_time = 0.0
	_stitches_heard = 0
	_flash = 0.0
	_can_skip = SaveSystem.setting(SEEN, false) as bool
	SaveSystem.set_setting(SEEN, true)
	_picture = Fabric.image(null, TOY_SIDE * 1.5)
	_picture.visible = false
	add_child(_picture)
	_words = UiStyle.column(6)
	_words.visible = false
	var fit: FitBox = UiStyle.fit(_words, 20.0)
	fit.name = "Words"
	fit.grow = ShopScreen.GROW
	fit.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fit.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	fit.anchor_left = 0.5
	add_child(fit)
	visible = true
	get_viewport().gui_release_focus()


func _write(name_key: StringName, kind: String, text: String) -> void:
	var title: Label = UiStyle.heading("", 92)
	title.name = "Name"
	title.text = tr(name_key)
	title.add_theme_font_size_override(&"font_size", _title_size(title.text))
	_words.add_child(title)
	var about: Label = UiStyle.label(kind, 36, Fabric.CREAM)
	about.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_words.add_child(about)
	var room: Vector2 = Vector2(600.0, 190.0)
	var rule: RichTextLabel = UiStyle.rich(32)
	rule.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	rule.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	rule.custom_minimum_size = room
	Fabric.fill_rich(rule, text, 32, 20, room)
	_words.add_child(rule)
	_next = Fabric.sewing_button(UiStyle.button_key(&"SEW_GO_ON", 34, Vector2(330.0, 82.0)))
	_next.name = "GoOn"
	_next.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_next.pressed.connect(close)
	_words.add_child(_next)


static func _title_size(text: String) -> int:
	return mini(92, floori(92.0 * 620.0 / maxf(UiStyle.title_font().get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1.0, 92).x, 1.0)))


## Straight to the end (from the second sewing on).
func skip() -> void:
	if _can_skip and step != Step.AWAKE:
		_awake()


func close() -> void:
	if not visible or step != Step.AWAKE:
		return
	visible = false
	if _portrait != null:
		_portrait.queue_free()
		_portrait = null
	finished.emit()


func _input(event: InputEvent) -> void:
	if not visible:
		return
	var pressed: bool = event.is_pressed() and not event.is_echo() and (event is InputEventMouseButton or event is InputEventKey or event is InputEventJoypadButton or event is InputEventScreenTouch)
	if step != Step.AWAKE:
		if pressed:
			skip()
			get_viewport().set_input_as_handled()
	elif event.is_action_pressed(&"ui_cancel"):
		get_viewport().set_input_as_handled()
		close()


func _process(delta: float) -> void:
	if not visible:
		return
	_time += delta
	_flash = maxf(_flash - delta * 3.0, 0.0)
	match step:
		Step.MEET:
			if _time >= MEET_SECONDS:
				_go(Step.SEW)
		Step.SEW:
			var done: int = floori(_time / SEW_SECONDS * float(STITCHES))
			if done > _stitches_heard and _stitches_heard < STITCHES:
				_stitches_heard = done
				AudioManager.play_sfx(&"sew_stitch", 0.92 + 0.04 * float(done))
			if _time >= SEW_SECONDS:
				_go(Step.PULL)
		Step.PULL:
			if _time >= PULL_SECONDS:
				_go(Step.SLEEP)
				_join()
		Step.SLEEP:
			if _time >= FRIGHT_AT and _time - delta < FRIGHT_AT:
				_fright()
			if _time >= SLEEP_SECONDS:
				_awake()
	_place()
	queue_redraw()


func _go(next: Step) -> void:
	step = next
	_time = 0.0


## The two become one, with its eyes still closed.
func _join() -> void:
	_flash = 0.35 if Settings.reduced_shake else 0.8
	_picture.visible = true
	if _portrait != null:
		_portrait.turning = true


func _fright() -> void:
	AudioManager.play_sfx(&"sew_fright")
	if _portrait != null:
		_portrait.play(&"fright")


func _awake() -> void:
	_picture.visible = true
	_go(Step.AWAKE)
	_words.visible = true
	AudioManager.play_sfx(&"sew_awake")
	if _portrait != null:
		_portrait.turning = true
		_portrait.hold(&"asleep", 0.0)
		_portrait.play(&"wake")
		AudioManager.play_sfx(_recipe.sfx)
	UiStyle.focus(_next)


## Where the toys meet, and later stands the Remendado.
func _center() -> Vector2:
	var to_side: float = clampf(_time / 0.35, 0.0, 1.0) if step == Step.AWAKE else 0.0
	return Vector2(size.x * lerpf(0.5, 0.27, smoothstep(0.0, 1.0, to_side)), size.y * 0.5)


## 1 = as drawn for 1080 lines.
func _unit() -> float:
	return minf(size.y / 720.0, size.x / 1300.0)


func _place() -> void:
	if not _picture.visible:
		return
	var u: float = _unit()
	var side: float = TOY_SIDE * 1.5 * u
	var pop: float = 1.0
	if step == Step.SLEEP and not Settings.reduced_shake:
		pop = 1.0 + 0.35 * exp(-_time * 7.0) * cos(_time * 22.0)
	if _part != null:
		side *= 0.8
	_picture.size = Vector2(side, side)
	_picture.pivot_offset = _picture.size * 0.5
	_picture.scale = Vector2(2.0 - pop, pop) if step == Step.SLEEP else Vector2.ONE
	_picture.position = _center() - _picture.size * 0.5
	for child: Node in _picture.get_children():
		(child as Control).scale = Vector2(u, u)
		(child as Control).position = Vector2(side - 150.0 * u, -10.0 * u)


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(UiStyle.NIGHT, 0.985))
	var c: Vector2 = _center()
	var u: float = _unit()
	if step >= Step.SLEEP:
		_draw_rays(c, u)
	if step <= Step.PULL:
		_draw_toys(c, u)
	if _flash > 0.0:
		draw_rect(Rect2(Vector2.ZERO, size), Color(1.0, 0.97, 0.85, _flash))


func _draw_rays(c: Vector2, u: float) -> void:
	var turn: float = 0.0 if Settings.reduced_shake else float(Time.get_ticks_msec()) * 0.00025
	for k: int in RAYS:
		var a: float = TAU * float(k) / float(RAYS) + turn
		var far: float = size.length()
		draw_colored_polygon(PackedVector2Array([c, c + Vector2.from_angle(a - 0.13) * far, c + Vector2.from_angle(a + 0.13) * far]), RAY)
	draw_circle(c, 250.0 * u, Color(GOLD, 0.12))


## The two faces, closer and closer, with the thread between them.
func _draw_toys(c: Vector2, u: float) -> void:
	var side: float = TOY_SIDE * u
	var apart: float = lerpf(size.x * 0.5 + side, side * 0.62, smoothstep(0.0, 1.0, clampf(_time / MEET_SECONDS, 0.0, 1.0))) if step == Step.MEET else side * 0.62
	if step == Step.PULL:
		apart = lerpf(side * 0.62, side * 0.36, _time / PULL_SECONDS)
	var shake: float = 0.0
	if step >= Step.SEW and not Settings.reduced_shake:
		shake = sin(_time * 40.0) * (2.0 if step == Step.SEW else 7.0) * u
	for way: float in [-1.0, 1.0]:
		var image: Texture2D = _left if way < 0.0 else _right
		var at: Vector2 = c + Vector2(way * apart + shake, 0.0)
		var plate: Vector2 = Vector2(side, side) * 1.12
		draw_style_box(_felt(), Rect2(at - plate * 0.5, plate))
		var box: Vector2 = image.get_size()
		box *= side * 0.86 / maxf(box.x, box.y)
		draw_texture_rect(image, Rect2(at - box * 0.5, box), false)
	if step == Step.MEET:
		return
	var done: float = 1.0 if step == Step.PULL else clampf(_time / SEW_SECONDS, 0.0, 1.0)
	var tight: float = 1.0 - 0.45 * _time / PULL_SECONDS if step == Step.PULL else 1.0
	var points: PackedVector2Array = PackedVector2Array()
	for k: int in STITCHES * 2 + 1:
		points.append(c + Vector2(shake + (1.0 if k % 2 == 0 else -1.0) * 58.0 * u * tight, lerpf(-side * 0.52, side * 0.52, float(k) / float(STITCHES * 2))))
	var reach: float = done * float(points.size() - 1)
	var last: int = floori(reach)
	var line: PackedVector2Array = points.slice(0, last + 1)
	var tip: Vector2 = points[last] if last >= points.size() - 1 else points[last].lerp(points[last + 1], reach - float(last))
	line.append(tip)
	if line.size() >= 2 and line[0] != line[1]:
		draw_polyline(line, Fabric.INK, (THREAD_WIDTH + 7.0) * u, true)
		draw_polyline(line, GOLD, THREAD_WIDTH * u, true)
	if step == Step.SEW:
		var box: Vector2 = Fabric.NEEDLE.get_size()
		box *= 170.0 * u / maxf(box.x, box.y)
		draw_texture_rect(Fabric.NEEDLE, Rect2(tip - box * Vector2(0.12, 0.88), box), false)


var _box: StitchBox


func _felt() -> StitchBox:
	if _box == null:
		_box = Fabric.panel(GOLD, Fabric.FELT_LIGHT, 0.0, 8.0)
	return _box
