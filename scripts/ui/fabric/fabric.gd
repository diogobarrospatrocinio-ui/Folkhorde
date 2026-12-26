class_name Fabric
extends RefCounted
## The fabric finish of the interface: the ready pieces of assets/ui/fabric (wool, felt, denim,
## buttons, measuring tape), how numbers are written on them, and the felt panels and sewing
## buttons of the menus. The pieces are four times the size they have on a phone of 844×390.

const INK: Color = Color("23153a")
const CREAM: Color = Color("fff6e4")
const PINK: Color = Color("ffd3cd")
const ICE: Color = Color("c4f0ee")
const TAPE_BACK: Color = Color("1e1a3c")
const BROWN: Color = Color("8a4437")
const DANGER: Color = Color("d8303c")
const GLOW: Color = Color("8bf0c2")
const GLOW_WAIT: Color = Color("5bc9a4")
## Felt of the menus.
const FELT: Color = Color("2a2150")
const FELT_LIGHT: Color = Color("3a2e6c")
const THREAD: Color = Color("cfc4ee")
const THREAD_SOFT: Color = Color("8d80c0")

## The cloth of the shop and of the choice of the sock.
const PAPER: Color = Color("fff3d6")
const PAPER_CARD: Color = Color("fff7e4")
const PAPER_SEAM: Color = Color("c9a876")
const YELLOW: Color = Color("ffd34d")
const ORANGE: Color = Color("ff8f4a")
const CLOTH_OFF: Color = Color("8d86a8")
const KIND: Color = Color("80604a")

## Canvas pixels of one pixel of a piece.
const SCALE: float = 0.5

const HEART: Texture2D = preload("res://assets/ui/fabric/vida_coracao.png")
const HEART_TORN: Texture2D = preload("res://assets/ui/fabric/vida_coracao_rasgado.png")
const LIFE_TRACK: Texture2D = preload("res://assets/ui/fabric/vida_trilho.png")
const KNIT: Texture2D = preload("res://assets/ui/fabric/vida_trico_azulejo.png")
const KNIT_BOSS: Texture2D = preload("res://assets/ui/fabric/chefe_trico_azulejo.png")
const THREAD_END: Texture2D = preload("res://assets/ui/fabric/vida_fio_solto.png")
const CREW: Texture2D = preload("res://assets/ui/fabric/turma_remendo.png")
const WAVE: Texture2D = preload("res://assets/ui/fabric/onda_etiqueta.png")
const WAVE_URGENT: Texture2D = preload("res://assets/ui/fabric/onda_etiqueta_urgente.png")
const SCRAPS: Texture2D = preload("res://assets/ui/fabric/retalhos_remendo.png")
const SCRAPS_ICON: Texture2D = preload("res://assets/ui/fabric/icone_retalhos.png")
const WRAP_SLACK: float = 6.0
const GOLDEN_THREAD: Texture2D = preload("res://assets/ui/hud_icons/linha_dourada.svg")
const NEEDLE: Texture2D = preload("res://assets/ui/hud_icons/agulha.svg")
const PAUSE: Texture2D = preload("res://assets/ui/fabric/pausa.png")
const LEVEL: Texture2D = preload("res://assets/ui/fabric/nivel_etiqueta.png")
const TAPE: Texture2D = preload("res://assets/ui/fabric/nivel_fita_azulejo.png")
const TAPE_END: Texture2D = preload("res://assets/ui/fabric/nivel_ponta.png")
const TRICK: Texture2D = preload("res://assets/ui/fabric/truque_base_pronto.png")
const TRICK_WAIT: Texture2D = preload("res://assets/ui/fabric/truque_base_recarga.png")
const CLOCK: Texture2D = preload("res://assets/ui/fabric/badalada_base.png")
const CLOCK_READY: Texture2D = preload("res://assets/ui/fabric/badalada_base_pronta.png")
const MARK_ON: Texture2D = preload("res://assets/ui/fabric/badalada_marca_acesa.png")
const MARK_OFF: Texture2D = preload("res://assets/ui/fabric/badalada_marca_apagada.png")
const STICK_RING: Texture2D = preload("res://assets/ui/fabric/direcional_anel.png")
const STICK_BUTTON: Texture2D = preload("res://assets/ui/fabric/direcional_botao.png")
const FELT_TILE: Texture2D = preload("res://assets/ui/fabric/feltro_azulejo.png")
const KNOB: Texture2D = preload("res://assets/ui/hud_icons/botao.svg")
const KNOB_LIT: Texture2D = preload("res://assets/ui/hud_icons/botao_aceso.svg")
const SCISSORS: Texture2D = preload("res://assets/ui/hud_icons/tesoura.svg")


static var _tags: RegEx


## Draws [param piece] centred on [param at]; [param size] = canvas pixels per pixel of the piece.
static func stamp(on: CanvasItem, piece: Texture2D, at: Vector2, size: float = SCALE, tint: Color = Color.WHITE) -> void:
	var box: Vector2 = piece.get_size() * size
	on.draw_texture_rect(piece, Rect2(at - box * 0.5, box), false, tint)


## Largest size up to [param wanted] at which [param text] is not wider than [param room].
static func font_size_for(text: String, wanted: int, room: float) -> int:
	var width: float = width_of(text, wanted)
	return wanted if width <= room else maxi(floori(float(wanted) * room / width), 8)


static func width_of(text: String, size: int) -> float:
	return UiStyle.TEXT_FONT.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1.0, size).x


## Largest size from [param wanted] down to [param smallest] at which [param text] (BBCode is
## ignored), broken in lines, fits in [param room].
static func size_that_fits(text: String, wanted: int, smallest: int, room: Vector2) -> int:
	var plain: String = plain_text(text)
	var size: int = wanted
	while size > smallest and height_of(plain, size, room.x) > room.y:
		size -= 1
	return size


## Height of [param plain] written with [param size] in lines of [param width].
static func height_of(plain: String, size: int, width: float) -> float:
	# Labels give each line a whole number of pixels and break a little earlier than the font says.
	var font: Font = UiStyle.TEXT_FONT
	var lines: int = roundi(font.get_multiline_string_size(plain, HORIZONTAL_ALIGNMENT_LEFT, width - WRAP_SLACK, size).y / font.get_height(size))
	return float(lines) * ceilf(font.get_height(size) + 0.5)


static func plain_text(bbcode: String) -> String:
	if _tags == null:
		_tags = RegEx.create_from_string("\\[/?[a-z]+[^\\]]*\\]")
	return _tags.sub(bbcode, "", true)


## Writes [param text] as large as it fits.
static func fill_rich(label: RichTextLabel, text: String, wanted: int, smallest: int, room: Vector2) -> void:
	var size: int = size_that_fits(text, wanted, smallest, room)
	for kind: StringName in [&"normal_font_size", &"bold_font_size"] as Array[StringName]:
		label.add_theme_font_size_override(kind, size)
	label.text = text


static func fill_label(label: Label, text: String, wanted: int, smallest: int, room: Vector2) -> void:
	label.add_theme_font_size_override(&"font_size", size_that_fits(text, wanted, smallest, room))
	label.text = text


## A picture that keeps its shape inside a square.
static func image(what: Texture2D, side: float) -> TextureRect:
	var out: TextureRect = TextureRect.new()
	out.texture = what
	out.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	out.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	out.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	out.custom_minimum_size = Vector2(side, side)
	out.mouse_filter = Control.MOUSE_FILTER_IGNORE
	out.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	out.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	return out


## Text with its left end and its middle line at [param at]. [param border] = width of the dark line.
static func write(on: CanvasItem, text: String, at: Vector2, size: int, color: Color, border: float = 0.17) -> void:
	var font: Font = UiStyle.TEXT_FONT
	# The digits and capitals of Fredoka are about 0.7 of the size.
	var place: Vector2 = at + Vector2(0.0, float(size) * 0.345)
	if border > 0.0:
		on.draw_string_outline(font, place, text, HORIZONTAL_ALIGNMENT_LEFT, -1.0, size, maxi(roundi(float(size) * border * 2.0), 2), INK)
	on.draw_string(font, place, text, HORIZONTAL_ALIGNMENT_LEFT, -1.0, size, color)


static func write_centered(on: CanvasItem, text: String, at: Vector2, size: int, color: Color, room: float = INF, border: float = 0.17) -> void:
	var fitted: int = font_size_for(text, size, room)
	write(on, text, at - Vector2(width_of(text, fitted) * 0.5, 0.0), fitted, color, border)


## "48/50": the first number large, the second smaller. Never wider than [param room].
## [param side]: 0 = starts at [param at], 0.5 = centred on it.
static func write_share(on: CanvasItem, first: String, second: String, at: Vector2, size: int, small: Color, room: float, side: float = 0.0) -> void:
	var share: float = 0.68
	var gap: float = float(size) * 0.08
	var width: float = width_of(first, size) + gap + width_of(second, roundi(float(size) * share))
	var k: float = minf(room / width, 1.0)
	var big: int = maxi(floori(float(size) * k), 8)
	var little: int = maxi(floori(float(size) * k * share), 8)
	var x: float = at.x - width * k * side
	write(on, second, Vector2(x + width_of(first, big) + gap * k, at.y + float(big - little) * 0.32), little, small)
	write(on, first, Vector2(x, at.y), big, CREAM)


## A band of knitting from [param from] with a round right end, [param size] pixels, 
## made of the stitches of [param tile].
static func knit(on: CanvasItem, tile: Texture2D, from: Vector2, size: Vector2) -> void:
	if size.x < 2.0:
		return
	var r: float = minf(size.y * 0.5, size.x)
	var points: PackedVector2Array = PackedVector2Array([from, from + Vector2(size.x - r, 0.0)])
	for k: int in range(1, 8):
		var a: float = -PI * 0.5 + PI * float(k) / 8.0
		points.append(from + Vector2(size.x - r + cos(a) * r, size.y * 0.5 + sin(a) * size.y * 0.5))
	points.append(from + Vector2(size.x - r, size.y))
	points.append(from + Vector2(0.0, size.y))
	var step: Vector2 = tile.get_size() * SCALE
	var places: PackedVector2Array = PackedVector2Array()
	for p: Vector2 in points:
		places.append((p - from) / step)
	on.draw_colored_polygon(points, Color.WHITE, places, tile)


## The name of a piece (first run and pause).
static func name_label(key: StringName) -> Label:
	var label: Label = UiStyle.label_key(key, 25, CREAM)
	label.add_theme_color_override(&"font_outline_color", INK)
	label.add_theme_constant_override(&"outline_size", 9)
	return label


# --- menus ------------------------------------------------------------------------------------

## A felt panel with a seam. [param edge] = colour of the seam and of the hem (rarity, choice).
static func panel(edge: Color = THREAD, felt: Color = FELT, hem: float = 0.0, margin: float = 24.0) -> StitchBox:
	var box: StitchBox = StitchBox.new()
	box.felt = felt
	box.thread = edge
	box.hem = hem
	box.set_content_margin_all(margin)
	return box


## A card of felt that is a button: hem in the colour of the rarity, lit when it is selected.
static func card_button(b: Button, edge: Color, felt: Color = FELT, picked: bool = false) -> void:
	var normal: StitchBox = panel(edge, felt.lightened(0.1) if picked else felt, 6.0, 18.0)
	if picked:
		normal.halo = UiStyle.GOLD
	var lit: StitchBox = panel(edge.lightened(0.2), felt.lightened(0.16), 6.0, 18.0)
	lit.halo = CREAM
	for state: StringName in [&"normal", &"disabled"] as Array[StringName]:
		b.add_theme_stylebox_override(state, normal)
	for state: StringName in [&"focus", &"hover", &"pressed"] as Array[StringName]:
		b.add_theme_stylebox_override(state, lit)
	for state: StringName in [&"font_color", &"font_focus_color", &"font_hover_color", &"font_pressed_color"] as Array[StringName]:
		b.add_theme_color_override(state, UiStyle.BONE)


## A small plate of felt that is a button (an attribute of the shop). [param marked] = explained now.
static func plate_button(b: Button, marked: bool = false) -> void:
	for state: StringName in [&"normal", &"disabled", &"focus", &"hover", &"pressed"] as Array[StringName]:
		var lit: bool = state != &"normal" and state != &"disabled"
		var box: StitchBox = panel(THREAD, FELT_LIGHT.lightened(0.14) if lit else FELT_LIGHT, 0.0, 6.0)
		box.roundness = 13.0
		box.seam = false
		if lit or marked:
			box.halo = CREAM if lit else UiStyle.GOLD
		b.add_theme_stylebox_override(state, box)


## A bar of felt being filled with thread (challenges of the album).
static func bar(color: Color, min_size: Vector2) -> ProgressBar:
	var b: ProgressBar = UiStyle.bar(color, min_size)
	var groove: StyleBoxFlat = UiStyle.flat(TAPE_BACK, 9)
	groove.border_color = INK
	groove.set_border_width_all(3)
	var yarn: StyleBoxFlat = UiStyle.flat(color, 9)
	yarn.border_color = INK
	yarn.set_border_width_all(3)
	b.add_theme_stylebox_override(&"background", groove)
	b.add_theme_stylebox_override(&"fill", yarn)
	return b


## A slider made of measuring tape, with a sewing button to pull.
static func tape_slider(slider: HSlider) -> HSlider:
	var track: StyleBoxTexture = StyleBoxTexture.new()
	track.texture = TAPE
	track.axis_stretch_horizontal = StyleBoxTexture.AXIS_STRETCH_MODE_TILE
	track.content_margin_top = 13.0
	track.content_margin_bottom = 13.0
	var groove: StyleBoxFlat = UiStyle.flat(TAPE_BACK, 9)
	groove.border_color = INK
	groove.set_border_width_all(3)
	groove.content_margin_top = 13.0
	groove.content_margin_bottom = 13.0
	slider.add_theme_stylebox_override(&"slider", groove)
	slider.add_theme_stylebox_override(&"grabber_area", track)
	slider.add_theme_stylebox_override(&"grabber_area_highlight", track)
	slider.add_theme_icon_override(&"grabber", KNOB)
	slider.add_theme_icon_override(&"grabber_highlight", KNOB_LIT)
	slider.add_theme_icon_override(&"grabber_disabled", KNOB)
	return slider


## A button that looks like a sewing button: cream, orange when it is selected.
static func sewing_button(b: Button, side: float = 34.0) -> Button:
	var looks: Dictionary[StringName, Array] = {
		&"normal": [Color("f0d3a0"), Color("fdeccb"), 0.0], &"hover": [Color("ff8f3c"), Color("ffb45c"), 0.0],
		&"focus": [Color("ff8f3c"), Color("ffb45c"), 0.0], &"pressed": [Color("e0702a"), Color("ff9a45"), 3.0],
		&"disabled": [Color("6f6688"), Color("877ea0"), 0.0]}
	for state: StringName in looks:
		var box: SewingButtonBox = SewingButtonBox.new()
		box.rim = looks[state][0] as Color
		box.face = looks[state][1] as Color
		box.down = looks[state][2] as float
		box.content_margin_left = side
		box.content_margin_right = side
		box.content_margin_top = 6.0
		box.content_margin_bottom = 12.0
		b.add_theme_stylebox_override(state, box)
	for state: StringName in [&"font_color", &"font_focus_color", &"font_hover_color", &"font_pressed_color", &"font_hover_pressed_color", &"font_disabled_color"] as Array[StringName]:
		b.add_theme_color_override(state, INK)
	return b


## A plain cloth button of the shop and of the choice of the sock: a dark edge, a face of one
## colour and a darker fold below it.
static func cloth_button(b: Button, color: Color = PAPER, side: float = 18.0) -> Button:
	for state: StringName in [&"normal", &"hover", &"focus", &"pressed", &"disabled"] as Array[StringName]:
		var box: ClothButtonBox = ClothButtonBox.new()
		var lit: bool = state == &"hover" or state == &"focus" or state == &"pressed"
		box.face = CLOTH_OFF if state == &"disabled" else (color.lightened(0.22) if lit else color)
		box.halo = Color.WHITE if lit else Color.TRANSPARENT
		box.down = 4.0 if state == &"pressed" else 0.0
		box.content_margin_left = side
		box.content_margin_right = side
		box.content_margin_top = 6.0
		box.content_margin_bottom = 6.0 + ClothButtonBox.FOLD
		b.add_theme_stylebox_override(state, box)
	for state: StringName in [&"font_color", &"font_focus_color", &"font_hover_color", &"font_pressed_color", &"font_hover_pressed_color"] as Array[StringName]:
		b.add_theme_color_override(state, INK)
	b.add_theme_color_override(&"font_disabled_color", Color("4d4569"))
	b.add_theme_constant_override(&"outline_size", 0)
	return b


## A sheet of cream cloth that is a button (offers of the shop, portraits). [param ring] = the
## colour around it; transparent = none.
static func paper_button(b: Button, ground: Color, seam: Color, ring: Color = Color.TRANSPARENT) -> void:
	for state: StringName in [&"normal", &"disabled", &"focus", &"hover", &"pressed"] as Array[StringName]:
		var lit: bool = state != &"normal" and state != &"disabled"
		var box: StitchBox = panel(seam, ground.lightened(0.3) if lit else ground, 0.0, 14.0)
		box.seam_width = 2.0
		box.halo = ring if ring.a > 0.0 else (Color.WHITE if lit else Color.TRANSPARENT)
		b.add_theme_stylebox_override(state, box)


## The felt under the plates of the shop and of the choice of the sock, with a thin seam.
static func quiet_panel(margin: float = 24.0, felt: Color = FELT, seam: Color = THREAD_SOFT) -> StitchBox:
	var box: StitchBox = panel(seam, felt, 0.0, margin)
	box.seam_width = 2.0
	return box


## Words, the picture of the scraps and an amount, in the middle of a button.
static func price_on(b: Button, before: String, amount: String, wanted: int, color: Color, room: Vector2) -> void:
	var row: HBoxContainer = UiStyle.row(12)
	row.name = "Price"
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var icon_side: float = float(wanted) * 1.3
	# The picture, the two gaps and the seam of the button.
	var letters: int = font_size_for(before + amount, wanted, room.x - icon_side - (56.0 if before != "" else 36.0))
	if before != "":
		row.add_child(ink_label(before, letters, color))
	row.add_child(image(SCRAPS_ICON, icon_side))
	row.add_child(ink_label(amount, letters, color))
	put(b, row, Rect2(Vector2.ZERO, room - Vector2(0.0, ClothButtonBox.FOLD)))


## "Vender: 20" with the picture of the scraps.
static func sell_on(b: Button, amount: int, wanted: int) -> void:
	for old: Node in b.get_children():
		b.remove_child(old)
		old.queue_free()
	var words: String = TranslationServer.translate(&"SHOP_SELL")
	price_on(b, words.get_slice("%d", 0).strip_edges(), str(amount), wanted, INK, b.custom_minimum_size)


## The night behind a whole page: blue, lighter at the top left.
static func night() -> TextureRect:
	var ramp: Gradient = Gradient.new()
	ramp.offsets = PackedFloat32Array([0.0, 0.55, 1.0])
	ramp.colors = PackedColorArray([Color("2c4a80"), Color("26386a"), Color("1a2144")])
	var picture: GradientTexture2D = GradientTexture2D.new()
	picture.gradient = ramp
	picture.width = 128
	picture.height = 64
	picture.fill_from = Vector2(0.15, 0.0)
	picture.fill_to = Vector2(1.0, 0.9)
	var out: TextureRect = TextureRect.new()
	out.name = "Night"
	out.texture = picture
	out.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	out.set_anchors_preset(Control.PRESET_FULL_RECT)
	return out


## Dark words on the cream cloth.
static func ink_label(text: String, size: int, color: Color = INK) -> Label:
	var out: Label = UiStyle.label(text, size, color)
	out.add_theme_constant_override(&"outline_size", 0)
	return out


## Puts [param what] inside [param on] at a fixed place.
static func put(on: Control, what: Control, place: Rect2) -> void:
	on.add_child(what)
	what.position = place.position
	what.custom_minimum_size = place.size
	what.size = place.size


## The picture of the scraps after the text of a button (price instead of the word).
static func with_scraps(b: Button, side: int = 42) -> Button:
	b.icon = SCRAPS_ICON
	b.icon_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	b.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	b.add_theme_constant_override(&"icon_max_width", side)
	b.add_theme_constant_override(&"h_separation", 8)
	return b


## The picture of the scraps and a number.
static func price(text: String, size: int, color: Color) -> HBoxContainer:
	var row: HBoxContainer = UiStyle.row(8)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var picture: TextureRect = TextureRect.new()
	picture.texture = SCRAPS_ICON
	picture.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	picture.custom_minimum_size = Vector2(float(size) * 1.35, float(size) * 1.1)
	picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(picture)
	row.add_child(UiStyle.label(text, size, color))
	return row
