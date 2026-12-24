class_name ChoiceCard
extends RefCounted
## The big card of the screens that stop the game: a picture, a name, what it is and its rule.
## Level-ups and the upgrades of the Truque use the same one.

const SIZE: Vector2 = Vector2(400.0, 440.0)
const ICON_SIDE: float = 128.0


## [param text] is BBCode. [param index] writes the number of the key on the corner.
static func make(picture: Texture2D, color: Color, rank: int, title: String, kind: String, text: String, index: int,
		size: Vector2 = SIZE, background: Color = UiStyle.PANEL) -> Button:
	var b: Button = UiStyle.button("", 24, size, &"")
	b.name = "Card%d" % (index + 1)
	UiStyle.card_button(b, color, background)
	var box: VBoxContainer = UiStyle.column(8, BoxContainer.ALIGNMENT_BEGIN)
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 24)
	b.add_child(box)
	var icon: RewardIcon = RewardIcon.picture_of(picture, color, rank, ICON_SIDE)
	icon.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	box.add_child(icon)
	for line: Array in [[title, 33, UiStyle.BONE], [kind, 23, color.lightened(0.15)]]:
		var words: Label = UiStyle.label(line[0] as String, line[1] as int, line[2] as Color)
		words.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		words.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		box.add_child(words)
	var rule: RichTextLabel = UiStyle.rich(26)
	rule.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	rule.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	rule.text = text
	box.add_child(rule)
	var number: Label = UiStyle.label(str(index + 1), 26, UiStyle.MUTED)
	number.position = Vector2(18.0, 8.0)
	b.add_child(number)
	return b
