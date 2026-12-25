class_name PickCard
extends Button
## A choice of the player as one big button: picture, what it is, its name and one sentence of at
## most two lines. The three cards at the right of the choice of the sock (with "Trocar") and the
## options they open (OptionsPage).

const NAME_SIZE: int = 34
const KIND_SIZE: int = 24
const SENTENCE_SIZE: int = 27
## The options are lower than the cards.
const OPTION_SENTENCE: int = 25
const SMALLEST: int = 24
const MOST_LINES: int = 2
const MARGIN: float = 18.0
const LINE: float = 29.0

var words: Label
var sentence: Label

var _kind: Label
var _change: Label
var _icon: Control
var _icon_side: float = 0.0


## [param kind] and [param change] can be empty (the options have neither).
static func make(place: Vector2, icon_side: float) -> PickCard:
	var out: PickCard = PickCard.new()
	out.custom_minimum_size = place
	out.size = place
	out._icon_side = icon_side
	out.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	UiStyle.follow_focus(out)
	out.pressed.connect(AudioManager.play_sfx.bind(&"ui_click"))
	out._kind = Fabric.ink_label("", KIND_SIZE, Fabric.THREAD)
	out._kind.name = "Kind"
	out.add_child(out._kind)
	out._change = Fabric.ink_label("", 26, UiStyle.GOLD)
	out._change.name = "Change"
	out._change.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	out.add_child(out._change)
	out.words = Fabric.ink_label("", NAME_SIZE, Fabric.CREAM)
	out.words.name = "Name"
	out.add_child(out.words)
	out.sentence = Fabric.ink_label("", SENTENCE_SIZE, Fabric.CREAM)
	out.sentence.name = "Sentence"
	out.sentence.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	out.sentence.add_theme_constant_override(&"line_spacing", -3)
	out.add_child(out.sentence)
	out.frame(false)
	return out


## Writes the card. [param texts] = the sentence, longest first: the first one that fits in two
## lines is used. [param locked] = the sentence says how to unlock it.
func write(picture: Texture2D, kind: String, title: String, texts: PackedStringArray, change: String = "", locked: bool = false) -> void:
	if _icon != null:
		remove_child(_icon)
		_icon.queue_free()
	var plate: RewardIcon = RewardIcon.picture_of(picture, Fabric.THREAD_SOFT, 0, _icon_side) if picture != null else RewardIcon.make(RewardIcon.Shape.MODE, false, _icon_side)
	plate.locked = locked
	plate.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_icon = plate
	Fabric.put(self, plate, Rect2(MARGIN + 4.0, (size.y - _icon_side) * 0.5, _icon_side, _icon_side))
	var left: float = MARGIN + _icon_side + 24.0
	var wide: float = size.x - left - MARGIN - 4.0
	var change_wide: float = Fabric.width_of(change, 26) + 6.0 if change != "" else 0.0
	_change.text = change
	_change.position = Vector2(size.x - MARGIN - 4.0 - change_wide, 10.0)
	_change.size = Vector2(change_wide, 34.0)
	_kind.visible = kind != ""
	_kind.position = Vector2(left, 11.0)
	_kind.size = Vector2(wide - change_wide - 8.0, 30.0)
	_kind.add_theme_font_size_override(&"font_size", Fabric.font_size_for(kind, KIND_SIZE, _kind.size.x))
	_kind.text = kind
	# An option has no caption: its texts stand in the middle.
	var top: float = 38.0
	words.position.x = left
	words.size = Vector2(wide, 42.0)
	words.add_theme_font_size_override(&"font_size", Fabric.font_size_for(title, NAME_SIZE, wide))
	words.add_theme_color_override(&"font_color", UiStyle.MUTED if locked else Fabric.CREAM)
	words.text = title
	top += 41.0
	sentence.custom_minimum_size = Vector2(wide, 0.0)
	sentence.add_theme_color_override(&"font_color", ShopCard.SALMON if locked else Fabric.CREAM)
	for said: String in texts:
		var letters: int = SENTENCE_SIZE if kind != "" else OPTION_SENTENCE
		while letters > SMALLEST and lines_of(said, letters, wide) > MOST_LINES:
			letters -= 1
		sentence.add_theme_font_size_override(&"font_size", letters)
		sentence.text = said
		if lines_of(said, letters, wide) <= MOST_LINES:
			break
	if kind == "":
		top = (size.y - 41.0 - LINE * float(mini(sentence_lines_in(wide), MOST_LINES))) * 0.5 + 41.0
	words.position.y = top - 41.0
	sentence.position = Vector2(left, top)
	sentence.size = Vector2(wide, size.y - top - 10.0)


func sentence_lines_in(wide: float) -> int:
	return lines_of(sentence.text, sentence.get_theme_font_size(&"font_size"), wide)


static func lines_of(said: String, letters: int, wide: float) -> int:
	var paragraph: TextParagraph = TextParagraph.new()
	paragraph.width = wide - Fabric.WRAP_SLACK
	paragraph.add_string(said, UiStyle.TEXT_FONT, letters)
	return paragraph.get_line_count()


## Lines the sentence takes now (tests).
func sentence_lines() -> int:
	return sentence_lines_in(sentence.custom_minimum_size.x)


## A golden ring around what is chosen. An option has no seam: its texts need the room.
func frame(chosen: bool, seam: bool = true) -> void:
	for state: StringName in [&"normal", &"disabled", &"focus", &"hover", &"pressed"] as Array[StringName]:
		var lit: bool = state != &"normal" and state != &"disabled"
		var box: StitchBox = Fabric.quiet_panel(0.0, Fabric.FELT.lightened(0.12) if lit else Fabric.FELT, UiStyle.GOLD if chosen else Fabric.THREAD_SOFT)
		box.seam = seam
		box.halo = Color.WHITE if lit else (UiStyle.GOLD if chosen else Color.TRANSPARENT)
		add_theme_stylebox_override(state, box)
