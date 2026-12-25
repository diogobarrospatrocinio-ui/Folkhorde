class_name EffectLine
extends RefCounted
## One effect of a card: the big number first ("+25%"), a few words after it ("de ritmo"). What
## helps is green, what costs is red, and both keep their sign. The numbers come from the data
## (StatText, RuleText); in the translations the number and the words are parted by a bar and
## the lines of a text by a slash: "+{value%}|de ritmo / {seconds} s, a cada {every_nth} amigos".

## DIM: something that is still to come.
enum Mood { PLAIN, GAIN, LOSS, DIM }

const BAR: String = "|"
const NEXT: String = " / "
## On felt and on the cream cards of the shop.
const GAIN_DARK: Color = Color("1f7a3d")
const LOSS_DARK: Color = Color("c22b34")
const DIM_INK: Color = Color("93816c")
## A line that says less than the item does (the full text has the rest).
const MORE: String = "…"

var number: String = ""
var words: String = ""
var mood: Mood = Mood.PLAIN


static func make(big: String, small: String, how: Mood = Mood.PLAIN) -> EffectLine:
	var out: EffectLine = EffectLine.new()
	out.number = big
	out.words = small
	out.mood = how
	return out


## The lines of a text already filled. A number with a sign is a gain or, with a minus, a loss.
static func parse(text: String) -> Array[EffectLine]:
	var out: Array[EffectLine] = []
	for part: String in text.split(NEXT, false):
		var bar: int = part.find(BAR)
		var big: String = part.left(bar).strip_edges() if bar >= 0 else ""
		var how: Mood = Mood.PLAIN
		if big.begins_with("+"):
			how = Mood.GAIN
		elif big.begins_with("-") or big.begins_with("−"):
			how = Mood.LOSS
		out.append(make(big, part.substr(bar + 1).strip_edges(), how))
	return out


static func of(modifier: StatModifierData, scale: float = 1.0) -> EffectLine:
	return make(StatText.big_number(modifier.stat, modifier.value * scale), StatText.short_words(modifier.stat),
		Mood.GAIN if StatText.is_good(modifier.stat, modifier.value) else Mood.LOSS)


static func of_all(modifiers: Array[StatModifierData], scale: float = 1.0) -> Array[EffectLine]:
	var out: Array[EffectLine] = []
	for modifier: StatModifierData in modifiers:
		if modifier != null:
			out.append(of(modifier, scale))
	return out


## The two that a card has room for: the first one and what it costs.
static func pick_two(lines: Array[EffectLine]) -> Array[EffectLine]:
	if lines.size() <= 2:
		return lines
	var second: EffectLine = lines[1]
	for k: int in range(1, lines.size()):
		if lines[k].mood == Mood.LOSS:
			second = lines[k]
			break
	return [lines[0], make(second.number, second.words + " " + MORE, second.mood)]


func plain() -> String:
	return words if number == "" else (number if words == "" else "%s %s" % [number, words])


static func plain_of(lines: Array[EffectLine]) -> String:
	var out: PackedStringArray = PackedStringArray()
	for line: EffectLine in lines:
		out.append(line.plain())
	return "\n".join(out)


func color(on_cream: bool) -> Color:
	match mood:
		Mood.GAIN:
			return GAIN_DARK if on_cream else UiStyle.MOSS
		Mood.LOSS:
			return LOSS_DARK if on_cream else UiStyle.RED
	return Fabric.INK if on_cream else UiStyle.GOLD


func rich(big: int, on_cream: bool) -> String:
	if number == "":
		return StatText.paint(words, DIM_INK if on_cream else Fabric.THREAD) if mood == Mood.DIM else words
	return "[font_size=%d]%s[/font_size]%s" % [big, StatText.paint(number, color(on_cream)), "" if words == "" else " " + words]


# --- as large as it fits ----------------------------------------------------------------------

## Writes the lines in [param label] as large as they fit in [param room], the number
## [param ratio] times larger than the words. Returns the size of the words. With
## [param most_lines] > 0 the text never has more lines than that.
static func write(label: RichTextLabel, lines: Array[EffectLine], wanted: int, smallest: int, room: Vector2,
		on_cream: bool = false, ratio: float = 1.3, most_lines: int = 0) -> int:
	var size: int = wanted
	while size > smallest and not _fits(lines, size, room, ratio, most_lines):
		size -= 1
	var out: PackedStringArray = PackedStringArray()
	for line: EffectLine in lines:
		out.append(line.rich(roundi(float(size) * ratio), on_cream))
	label.add_theme_font_size_override(&"normal_font_size", size)
	label.text = "\n".join(out)
	return size


static func _fits(lines: Array[EffectLine], size: int, room: Vector2, ratio: float, most_lines: int) -> bool:
	var seen: Vector2 = measure(lines, size, room.x, ratio)
	return seen.y <= room.y and (most_lines <= 0 or roundi(seen.x) <= most_lines)


## How many lines the effects take in [param width], and their height.
static func measure(lines: Array[EffectLine], size: int, width: float, ratio: float = 1.3) -> Vector2:
	var out: Vector2 = Vector2.ZERO
	for line: EffectLine in lines:
		var text: TextParagraph = TextParagraph.new()
		# A label breaks a little earlier than the font says.
		text.width = width - Fabric.WRAP_SLACK
		if line.number != "":
			text.add_string(line.number, UiStyle.TEXT_FONT, roundi(float(size) * ratio))
		if line.words != "":
			text.add_string(("" if line.number == "" else " ") + line.words, UiStyle.TEXT_FONT, size)
		out.x += float(text.get_line_count())
		for k: int in text.get_line_count():
			out.y += ceilf(text.get_line_size(k).y) + 1.0
	return out
