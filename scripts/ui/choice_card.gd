class_name ChoiceCard
extends RefCounted
## The big card of the screens that stop the game: a picture, a name, what it is and its rule.
## Level-ups and the upgrades of the Truque use the same one.

const SIZE: Vector2 = Vector2(490.0, 460.0)
## The stage of the seam: nothing is written outside this margin.
const EDGE: float = 30.0
const GAP: float = 6.0
const ICON_SIDE: float = 112.0
const TITLE_TEXT: int = 38
const TITLE_ROOM: float = 84.0
const KIND_TEXT: int = 27
const KIND_ROOM: float = 35.0
const RULE_TEXT: int = 36
## No text of a card is ever smaller than this (a test looks at every card of the game).
const SMALLEST: int = 22


## [param text] is BBCode. [param index] writes the number of the key on the corner.
static func make(picture: Texture2D, color: Color, rank: int, title: String, kind: String, text: String, index: int,
		size: Vector2 = SIZE, felt: Color = Fabric.FELT) -> Button:
	var b: Button = UiStyle.button("", 24, size, &"")
	b.name = "Card%d" % (index + 1)
	Fabric.card_button(b, color, felt)
	var box: VBoxContainer = UiStyle.column(int(GAP), BoxContainer.ALIGNMENT_BEGIN)
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, int(EDGE))
	b.add_child(box)
	var icon: RewardIcon = RewardIcon.picture_of(picture, color, rank, ICON_SIDE)
	icon.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	box.add_child(icon)
	var wide: float = size.x - EDGE * 2.0
	var left: float = size.y - EDGE * 2.0 - ICON_SIDE - GAP * 3.0
	for line: Array in [[title, TITLE_TEXT, UiStyle.BONE, TITLE_ROOM], [kind, KIND_TEXT, color.lightened(0.15), KIND_ROOM]]:
		var words: Label = UiStyle.label("", line[1] as int, line[2] as Color)
		words.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		words.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		words.custom_minimum_size.x = wide
		Fabric.fill_label(words, line[0] as String, line[1] as int, SMALLEST, Vector2(wide, line[3] as float))
		box.add_child(words)
		left -= words.get_minimum_size().y
	var rule: RichTextLabel = UiStyle.rich(RULE_TEXT)
	rule.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	rule.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	rule.custom_minimum_size.x = wide
	Fabric.fill_rich(rule, text, RULE_TEXT, SMALLEST, Vector2(wide, left))
	box.add_child(rule)
	var number: Label = UiStyle.label(str(index + 1), 26, UiStyle.MUTED)
	number.position = Vector2(30.0, 22.0)
	b.add_child(number)
	return b
