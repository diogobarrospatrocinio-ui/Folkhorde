class_name SockStrips
extends Control
## What is good and bad about a sock, one strip of cloth per line: the big number at the left and
## the explanation at its right, green or red. Up to four lines go one below the other; from five
## on, the first one takes the whole width and the others go in pairs.

const GOOD: Color = Color("245a42")
const BAD: Color = Color("6b2433")
const NEUTRAL: Color = Color("3a2e6c")
const GAP: float = 14.0
const ONE_COLUMN: int = 4
const SIDE: float = 20.0
## Column of the numbers when the strips take the whole width.
const NUMBER_WIDTH: float = 136.0
const NUMBER_BIG: int = 50
const NUMBER_SMALL: int = 38
const WORDS_BIG: int = 32
const WORDS_SMALL: int = 27
const SMALLEST: int = 24
const TALLEST: float = 124.0


## Shows [param lines] in [param room]. [param colored] = green and red; otherwise every strip has
## the colour of the felt (the details of a sock are neither good nor bad).
func show_lines(good: Array[EffectLine], bad: Array[EffectLine], room: Vector2, colored: bool = true) -> void:
	for old: Node in get_children():
		remove_child(old)
		old.queue_free()
	custom_minimum_size = room
	size = room
	var all: Array[EffectLine] = good.duplicate()
	all.append_array(bad)
	if all.is_empty():
		return
	var paired: bool = all.size() > ONE_COLUMN
	var rows: int = all.size() if not paired else 1 + ceili(float(all.size() - 1) / 2.0)
	var half: float = (room.x - GAP) * 0.5
	# The rows with more words are taller; what is left is shared by all of them.
	var talls: PackedFloat32Array = PackedFloat32Array()
	talls.resize(rows)
	for k: int in all.size():
		var row: int = row_of(k, paired)
		talls[row] = maxf(talls[row], height_for(all[k], room.x if _whole(k, all.size(), paired) else half, not paired))
	var left_over: float = room.y - GAP * float(rows - 1)
	for tall: float in talls:
		left_over -= tall
	var top: float = 0.0
	for row: int in rows:
		var tall: float = clampf(talls[row] + left_over / float(rows), 0.0, maxf(TALLEST, talls[row]))
		for k: int in all.size():
			if row_of(k, paired) != row:
				continue
			var whole: bool = _whole(k, all.size(), paired)
			var ground: Color = NEUTRAL if not colored else (GOOD if k < good.size() else BAD)
			var ink: Color = UiStyle.GOLD if not colored else (UiStyle.MOSS if k < good.size() else ShopCard.SALMON)
			var strip: Panel = make(all[k], Vector2(room.x if whole else half, tall), ground, ink, not paired)
			strip.name = "Strip%d" % (k + 1)
			strip.position = Vector2(0.0 if whole or k % 2 == 1 else half + GAP, top)
			add_child(strip)
		top += tall + GAP


static func row_of(k: int, paired: bool) -> int:
	return k if not paired else ceili(float(k) / 2.0)


## The first one and a last one without a pair take the whole width.
static func _whole(k: int, count: int, paired: bool) -> bool:
	return not paired or k == 0 or (k == count - 1 and k % 2 == 1)


## Width left for the words after the number.
static func _words_left(line: EffectLine, aligned: bool) -> float:
	if line.number == "":
		return SIDE
	return SIDE + (NUMBER_WIDTH + 24.0 if aligned else Fabric.width_of(line.number, NUMBER_SMALL) + 18.0)


## Height a strip needs with the smallest letters.
static func height_for(line: EffectLine, wide: float, aligned: bool) -> float:
	return Fabric.height_of(Fabric.plain_text(line.words), SMALLEST, wide - _words_left(line, aligned) - SIDE + 4.0) + 14.0


## One strip. [param aligned] = the numbers of all strips share one column.
static func make(line: EffectLine, room: Vector2, ground: Color, ink: Color, aligned: bool) -> Panel:
	var out: Panel = Panel.new()
	var box: StyleBoxFlat = UiStyle.flat(ground, 20)
	# The line of the power has its word in gold.
	var power: bool = line.words.contains("[b]")
	box.border_color = UiStyle.GOLD if power else Fabric.INK
	box.set_border_width_all(4)
	out.add_theme_stylebox_override(&"panel", box)
	out.mouse_filter = Control.MOUSE_FILTER_IGNORE
	out.custom_minimum_size = room
	out.size = room
	var left: float = SIDE
	if line.number != "":
		var letters: int = mini(NUMBER_BIG if aligned else NUMBER_SMALL, floori((room.y - 14.0) / 1.24))
		var column: float = NUMBER_WIDTH if aligned else Fabric.width_of(line.number, letters) + 4.0
		var number: Label = Fabric.ink_label(line.number, Fabric.font_size_for(line.number, letters, column), ink)
		number.name = "Number"
		number.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		if aligned:
			number.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		Fabric.put(out, number, Rect2(left, 5.0, column, room.y - 10.0))
		left = _words_left(line, aligned)
	if power:
		_write_power(out, line.words, Rect2(left, 4.0, room.x - left - SIDE + 4.0, room.y - 8.0), aligned)
		return out
	var words: Label = Fabric.ink_label("", WORDS_BIG, Fabric.CREAM)
	words.name = "Words"
	words.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	words.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	words.add_theme_constant_override(&"line_spacing", -2)
	var free: Vector2 = Vector2(room.x - left - SIDE + 4.0, room.y - 8.0)
	Fabric.put(out, words, Rect2(left, 4.0, free.x, free.y))
	Fabric.fill_label(words, line.words, WORDS_BIG if aligned else WORDS_SMALL, SMALLEST, free)
	return out


static func _write_power(on: Panel, text: String, place: Rect2, aligned: bool) -> void:
	var words: RichTextLabel = RichTextLabel.new()
	words.name = "Words"
	words.bbcode_enabled = true
	words.scroll_active = false
	words.fit_content = false
	words.mouse_filter = Control.MOUSE_FILTER_IGNORE
	words.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	words.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	words.add_theme_color_override(&"default_color", Fabric.CREAM)
	words.add_theme_font_override(&"bold_font", UiStyle.TEXT_FONT)
	Fabric.put(on, words, place)
	Fabric.fill_rich(words, text.replace("[b]", "[b][color=#%s]" % UiStyle.GOLD.to_html(false)).replace("[/b]", "[/color][/b]"),
		WORDS_BIG + 2 if aligned else WORDS_SMALL + 3, SMALLEST, place.size)
