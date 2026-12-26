class_name ChoiceCard
extends RefCounted
## The big card of the screens that stop the game: a picture, a name, what it is and its effects,
## each one with its big number first (EffectLine). Level-ups and the upgrades of the Truque use the
## same one. Both screens are drawn on 1688 × 780, like the shop: 24 units = 12 pixels on a phone.

const SIZE: Vector2 = Vector2(524.0, 472.0)
## The stage of the seam: nothing is written outside this margin.
const EDGE: float = 30.0
const GAP: float = 6.0
const ICON_SIDE: float = 108.0
const TITLE_TEXT: int = 40
const TITLE_ROOM: float = 92.0
const KIND_TEXT: int = 27
const KIND_ROOM: float = 35.0
const RULE_TEXT: int = 36
const FOOT_TEXT: int = 26
## The number is this many times larger than its words.
const RATIO: float = 1.6
## No text of a card is ever smaller than this (a test looks at every card of the game).
const SMALLEST: int = 24


## [param foot] = a last quiet line (the sum of the levels). [param index] writes the number of
## the key on the corner.
static func make(picture: Texture2D, color: Color, rank: int, title: String, kind: String, effects: Array[EffectLine], foot: String, index: int,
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
		left -= Fabric.height_of(words.text, words.get_theme_font_size(&"font_size"), wide)
	var sum: Label = null
	if foot != "":
		sum = UiStyle.label("", FOOT_TEXT, Fabric.THREAD)
		sum.name = "Foot"
		sum.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		sum.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		sum.custom_minimum_size.x = wide
		Fabric.fill_label(sum, foot, FOOT_TEXT, SMALLEST, Vector2(wide, 66.0))
		left -= Fabric.height_of(foot, sum.get_theme_font_size(&"font_size"), wide) + GAP
	var rule: RichTextLabel = UiStyle.rich(RULE_TEXT)
	rule.name = "Effects"
	rule.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	rule.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	rule.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	rule.custom_minimum_size = Vector2(wide, left)
	EffectLine.write(rule, effects, RULE_TEXT, SMALLEST, Vector2(wide, left), false, RATIO)
	box.add_child(rule)
	if sum != null:
		box.add_child(sum)
	var number: Label = UiStyle.label(str(index + 1), 26, UiStyle.MUTED)
	number.position = Vector2(30.0, 22.0)
	# It is the key to press: with the fingers it means nothing.
	number.visible = not TouchControls.in_use
	b.add_child(number)
	return b
