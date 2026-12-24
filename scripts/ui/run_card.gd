class_name RunCard
extends SubViewport
## Card da Partida (design section 12.4): the best moment of the run as a picture to share,
## in 16:9 or 9:16. The 3D scene is the still of the replay (same world, its own camera); the
## numbers, the MVP and the Código de Desafio are drawn over it. Rendered once.

enum Format { WIDE, TALL }

const SIZES: Dictionary[Format, Vector2i] = {Format.WIDE: Vector2i(1920, 1080), Format.TALL: Vector2i(1080, 1920)}
const SUFFIXES: Dictionary[Format, String] = {Format.WIDE: "16x9", Format.TALL: "9x16"}
const NIGHT: Color = Color(0.07, 0.03, 0.13)
const GOLD: Color = Color(1.0, 0.82, 0.32)
const CREAM: Color = Color(1.0, 0.96, 0.86)
const LILAC: Color = Color(0.82, 0.74, 1.0)
const PORTRAIT_PIXELS: int = 420
## How far the camera of each format is, against the one of the replay.
const WIDE_DISTANCE: float = 0.92
const TALL_DISTANCE: float = 1.12

var format: Format = Format.WIDE
var info: Dictionary = {}

var _canvas: Control
var _bold: FontVariation


## [param summary]: RunStats.snapshot() plus "code", "guardian_name", "mode_name", "mvp_name".
static func create(the_format: Format, summary: Dictionary, stage: ReplayStage, portrait: Texture2D) -> RunCard:
	var card: RunCard = RunCard.new()
	card.name = "Card_%s" % SUFFIXES[the_format]
	card.format = the_format
	card.info = summary
	card.size = SIZES[the_format]
	card.msaa_3d = Viewport.MSAA_4X
	card.render_target_update_mode = SubViewport.UPDATE_DISABLED
	if stage != null and stage.is_inside_tree():
		card.world_3d = stage.get_world_3d()
		card._place_camera(stage)
	card._build(portrait)
	return card


func suffix() -> String:
	return SUFFIXES[format]


## Every text on the card (tests).
func texts() -> PackedStringArray:
	var out: PackedStringArray = PackedStringArray()
	for node: Node in _canvas.find_children("*", "Label", true, false):
		out.append((node as Label).text)
	return out


func _place_camera(stage: ReplayStage) -> void:
	var source: Camera3D = stage.camera
	var camera: Camera3D = Camera3D.new()
	camera.fov = source.fov
	camera.far = source.far
	add_child(camera)
	var back: Vector3 = source.global_basis.z
	var distance: float = stage.config.distance_peak
	if format == Format.WIDE:
		# The horde at the right of the texts.
		camera.transform = Transform3D(source.global_basis, source.global_position + back * distance * (WIDE_DISTANCE - 1.0))
		camera.h_offset = -distance * 0.3
	else:
		# A tall picture: the horde above the middle.
		camera.fov = source.fov * 1.25
		camera.transform = Transform3D(source.global_basis, source.global_position + back * distance * (TALL_DISTANCE - 1.0))
		camera.v_offset = -distance * 0.12
	camera.current = true


func _build(portrait: Texture2D) -> void:
	_bold = FontVariation.new()
	_bold.base_font = UiStyle.TEXT_FONT
	_bold.variation_embolden = 0.35
	_canvas = Control.new()
	_canvas.name = "Canvas"
	_canvas.size = Vector2(size)
	add_child(_canvas)
	if format == Format.WIDE:
		_build_wide(portrait)
	else:
		_build_tall(portrait)
	var frame: Panel = Panel.new()
	var box: StyleBoxFlat = StyleBoxFlat.new()
	box.draw_center = false
	box.border_color = GOLD
	box.set_border_width_all(8)
	box.set_corner_radius_all(28)
	frame.add_theme_stylebox_override(&"panel", box)
	frame.position = Vector2(22.0, 22.0)
	frame.size = Vector2(size) - Vector2(44.0, 44.0)
	_canvas.add_child(frame)


func _build_wide(portrait: Texture2D) -> void:
	_shade(Rect2(0.0, 0.0, 1300.0, 1080.0), Vector2(0.0, 0.0), Vector2(1.0, 0.0), 0.94)
	_shade(Rect2(0.0, 760.0, 1920.0, 320.0), Vector2(0.0, 1.0), Vector2(0.0, 0.0), 0.8)
	_text(tr(&"GAME_TITLE"), 118, GOLD, Rect2(76.0, 48.0, 900.0, 140.0), HORIZONTAL_ALIGNMENT_LEFT, true).add_theme_font_override(&"font", UiStyle.title_font())
	_text("%s  ·  %s" % [tr(&"CARD_GAME_SUBTITLE"), tr(&"CARD_SLOGAN")], 38, LILAC, Rect2(82.0, 188.0, 900.0, 54.0))
	_peak(Rect2(76.0, 252.0, 860.0, 230.0), 200, HORIZONTAL_ALIGNMENT_LEFT)
	_text(_peak_caption(), 40, CREAM, Rect2(82.0, 478.0, 860.0, 56.0))
	_number(_force(), tr(_force_key()), Rect2(82.0, 560.0, 270.0, 150.0), HORIZONTAL_ALIGNMENT_LEFT)
	_number(_waves_text(), tr(&"CARD_WAVES") if not _won() else tr(&"CARD_WON"), Rect2(370.0, 560.0, 270.0, 150.0), HORIZONTAL_ALIGNMENT_LEFT)
	_number(info.get("guardian_name", "") as String, _guardian_caption(), Rect2(658.0, 560.0, 340.0, 150.0), HORIZONTAL_ALIGNMENT_LEFT)
	_mvp(portrait, Rect2(76.0, 744.0, 860.0, 264.0))
	_code_box(Rect2(1190.0, 818.0, 654.0, 190.0))


func _build_tall(portrait: Texture2D) -> void:
	_shade(Rect2(0.0, 0.0, 1080.0, 560.0), Vector2(0.0, 0.0), Vector2(0.0, 1.0), 0.94)
	_shade(Rect2(0.0, 900.0, 1080.0, 1020.0), Vector2(0.0, 0.72), Vector2(0.0, 0.0), 0.96)
	_text(tr(&"GAME_TITLE"), 138, GOLD, Rect2(60.0, 64.0, 960.0, 170.0), HORIZONTAL_ALIGNMENT_CENTER, true).add_theme_font_override(&"font", UiStyle.title_font())
	_text(tr(&"CARD_GAME_SUBTITLE"), 48, LILAC, Rect2(60.0, 226.0, 960.0, 66.0), HORIZONTAL_ALIGNMENT_CENTER)
	_text(tr(&"CARD_SLOGAN"), 44, CREAM, Rect2(60.0, 290.0, 960.0, 62.0), HORIZONTAL_ALIGNMENT_CENTER)
	_peak(Rect2(60.0, 924.0, 960.0, 240.0), 214, HORIZONTAL_ALIGNMENT_CENTER)
	_text(_peak_caption(), 42, CREAM, Rect2(60.0, 1160.0, 960.0, 58.0), HORIZONTAL_ALIGNMENT_CENTER)
	_number(_force(), tr(_force_key()), Rect2(56.0, 1236.0, 310.0, 150.0), HORIZONTAL_ALIGNMENT_CENTER)
	_number(_waves_text(), tr(&"CARD_WAVES") if not _won() else tr(&"CARD_WON"), Rect2(385.0, 1236.0, 310.0, 150.0), HORIZONTAL_ALIGNMENT_CENTER)
	_number(info.get("guardian_name", "") as String, _guardian_caption(), Rect2(714.0, 1236.0, 310.0, 150.0), HORIZONTAL_ALIGNMENT_CENTER)
	_mvp(portrait, Rect2(76.0, 1414.0, 928.0, 220.0))
	_code_box(Rect2(140.0, 1664.0, 800.0, 196.0))


func _won() -> bool:
	return bool(info.get("victory", false))


func _waves_text() -> String:
	return "%d/%d" % [int(info.get("wave", 1)), int(info.get("last_wave", 15))]


## "Guardião · Noite Eterna"
func _guardian_caption() -> String:
	var mode_name: String = info.get("mode_name", "") as String
	return tr(&"CARD_GUARDIAN") if mode_name == "" else "%s · %s" % [tr(&"CARD_GUARDIAN"), mode_name]


## The "+73!" of the biggest purification.
func _peak(rect: Rect2, font_size: int, alignment: HorizontalAlignment) -> void:
	var label: Label = _text(_peak_text(), font_size, GOLD, rect, alignment, true)
	label.add_theme_color_override(&"font_outline_color", Color(0.3, 0.1, 0.02))
	label.add_theme_constant_override(&"outline_size", 34)


func _biggest() -> int:
	return int(info.get("biggest_purification", 0))


## The biggest Onda de Purificação; a run without one shows all the creatures it purified, or
## the enemies it beat if there were none.
func _peak_text() -> String:
	if _biggest() > 0:
		return "+%d!" % _biggest()
	return "+%d!" % _purified() if _purified() > 0 else str(int(info.get("kills_inside", 0)) + int(info.get("kills_outside", 0)))


func _peak_caption() -> String:
	if _biggest() > 0:
		return tr(&"CARD_BIGGEST")
	return tr(&"CARD_ALL_PURIFIED") if _purified() > 0 else tr(&"CARD_ALL_BEATEN")


func _purified() -> int:
	return int(info.get("conversions", 0))


func _number(value: String, caption: String, rect: Rect2, alignment: HorizontalAlignment) -> void:
	_text(value, 84, CREAM, Rect2(rect.position, Vector2(rect.size.x, 108.0)), alignment, true)
	_text(caption, 32, LILAC, Rect2(rect.position + Vector2(0.0, 104.0), Vector2(rect.size.x, 44.0)), alignment)


## Portrait, name and kills of the unit type that did the most damage.
func _mvp(portrait: Texture2D, rect: Rect2) -> void:
	var unit_name: String = info.get("mvp_name", "") as String
	if unit_name == "" or portrait == null:
		return
	var side: float = rect.size.y
	var disc: Panel = Panel.new()
	var box: StyleBoxFlat = StyleBoxFlat.new()
	box.bg_color = Color(0.2, 0.1, 0.34, 0.95)
	box.border_color = GOLD
	box.set_border_width_all(6)
	box.set_corner_radius_all(int(side * 0.5))
	box.corner_detail = 20
	disc.add_theme_stylebox_override(&"panel", box)
	disc.position = rect.position
	disc.size = Vector2(side, side)
	_canvas.add_child(disc)
	var picture: TextureRect = TextureRect.new()
	picture.texture = portrait
	picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	picture.position = rect.position + Vector2.ONE * side * 0.08
	picture.size = Vector2.ONE * side * 0.84
	_canvas.add_child(picture)
	var x: float = rect.position.x + side + 34.0
	var width: float = rect.end.x - x
	var top: float = rect.position.y + side * 0.5 - 112.0
	_text(tr(&"CARD_MVP"), 34, LILAC, Rect2(x, top, width, 46.0))
	_text(unit_name, 66, GOLD, Rect2(x, top + 44.0, width, 90.0), HORIZONTAL_ALIGNMENT_LEFT, true)
	_text(info.get("mvp_tag", "") as String, 30, LILAC, Rect2(x, top + 128.0, width, 42.0))
	_text(tr(&"CARD_MVP_KILLS") % int(info.get("mvp_kills", 0)), 36, CREAM, Rect2(x, top + 170.0, width, 50.0))


func _code_box(rect: Rect2) -> void:
	var panel: Panel = Panel.new()
	var box: StyleBoxFlat = StyleBoxFlat.new()
	box.bg_color = GOLD
	box.set_corner_radius_all(24)
	panel.add_theme_stylebox_override(&"panel", box)
	panel.position = rect.position
	panel.size = rect.size
	_canvas.add_child(panel)
	var code: String = info.get("code", "") as String
	var seed_text: String = tr(&"CARD_SEED") % int(info.get("seed", 0))
	_text(tr(&"CARD_PLAY_THE_SAME"), 32, NIGHT, Rect2(rect.position + Vector2(20.0, 8.0), Vector2(rect.size.x - 40.0, 44.0)), HORIZONTAL_ALIGNMENT_CENTER, false, false)
	_text(code if code != "" else seed_text, 78, NIGHT, Rect2(rect.position + Vector2(20.0, 44.0), Vector2(rect.size.x - 40.0, 100.0)), HORIZONTAL_ALIGNMENT_CENTER, true, false)
	if code != "":
		_text(seed_text, 24, NIGHT, Rect2(rect.position + Vector2(20.0, rect.size.y - 40.0), Vector2(rect.size.x - 40.0, 34.0)), HORIZONTAL_ALIGNMENT_CENTER, false, false)


## A label that shrinks until its text fits.
func _text(text: String, font_size: int, color: Color, rect: Rect2, alignment: HorizontalAlignment = HORIZONTAL_ALIGNMENT_LEFT, bold: bool = false, outline: bool = true) -> Label:
	var label: Label = Label.new()
	var font: Font = _bold as Font if bold else UiStyle.TEXT_FONT
	var fitted: int = font_size
	while fitted > 12 and font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1.0, fitted).x > rect.size.x:
		fitted -= 2
	label.text = text
	label.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	label.add_theme_font_override(&"font", font)
	label.add_theme_font_size_override(&"font_size", fitted)
	label.add_theme_color_override(&"font_color", color)
	if outline:
		label.add_theme_color_override(&"font_outline_color", Color(0.05, 0.02, 0.1, 0.95))
		label.add_theme_constant_override(&"outline_size", maxi(int(fitted / 6.0), 6))
	label.horizontal_alignment = alignment
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.position = rect.position
	label.size = rect.size
	_canvas.add_child(label)
	return label


## Night that fades out from [param from] to [param to] (0..1 inside the rectangle).
func _shade(rect: Rect2, from: Vector2, to: Vector2, alpha: float) -> void:
	var gradient: Gradient = Gradient.new()
	gradient.offsets = PackedFloat32Array([0.0, 0.45, 1.0])
	gradient.colors = PackedColorArray([Color(NIGHT, alpha), Color(NIGHT, alpha * 0.82), Color(NIGHT, 0.0)])
	var texture: GradientTexture2D = GradientTexture2D.new()
	texture.gradient = gradient
	texture.fill_from = from
	texture.fill_to = to
	texture.width = 64
	texture.height = 64
	var shade: TextureRect = TextureRect.new()
	shade.texture = texture
	shade.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	shade.position = rect.position
	shade.size = rect.size
	_canvas.add_child(shade)


## The holey sock has no horde: her number is how many toys she set free in one wave.
func _force() -> String:
	return str(int(info.get("max_freed" if info.get("no_allies", false) else "max_force", 0)))


func _force_key() -> StringName:
	return &"CARD_MAX_FREED" if info.get("no_allies", false) else &"CARD_MAX_FORCE"
