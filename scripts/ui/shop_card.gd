class_name ShopCard
extends Button
## An offer of the shop on a card of cream cloth. What it does is written on it, in two lines at
## most, the number first and larger; a weapon has a third one, what waits for it at level IV. Touching the card selects it, its price buys it and the
## padlock keeps it. A long touch or the right button asks for the whole text.

signal buy_pressed()
signal lock_pressed()
signal full_text_asked()

const SIZE: Vector2 = Vector2(310.0, 370.0)
const EDGE: float = 20.0
const ICON: float = 82.0
const WIDTH: float = SIZE.x - EDGE * 2.0
const TITLE_TOP: float = 109.0
const TITLE_SIZE: int = 30
const TITLE_LINE: float = 36.0
## A title of two lines is written small, with the lines close together.
const TITLE_LINE_SMALL: float = 29.0
## With six offers (prize of a door) every card is narrower: a smaller picture leaves the room for
## one more line of text.
const NARROW_EDGE: float = 16.0
const NARROW_ICON: float = 60.0
const NARROW_TITLE_TOP: float = 90.0
const NARROW_LINES: int = 4
## No text of the shop is smaller than this: 12 pixels on a phone of 844×390.
const SMALLEST: int = 24
const LARGEST: int = 26
const MOST_LINES: int = 3
const PRICE_HEIGHT: float = 88.0
const PRICE_TOP: float = 268.0
## Least room between the text and the price.
const PRICE_GAP: float = 3.0
## The tag ends above the icon and the circle of the padlock.
const TAG_HEIGHT: float = 38.0
const TAG_TOP: float = -15.0
const TAG_LINE: float = 30.0
const HOLD_SECONDS: float = 0.5
const GREEN: Color = Color("7ce899")
const BARGAIN: Color = Color("ffd34f")
const DISCOUNT: Vector2 = Vector2(82.0, 34.0)
const CREDIT: Color = Color("ffcfa8")
const SALMON: Color = Color("ff8a80")
## Ground by rarity: common, rare, epic, legendary.
const GROUNDS: Array[Color] = [Fabric.PAPER_CARD, Color("cfe3ff"), Color("e7d8ff"), Color("ffe2a0")]

var price: Button
var padlock: LockButton
## Text of the tag at the top; empty = none.
var tag: String = ""
var effects: RichTextLabel
## Width of this card, of its margins and of what is written on it.
var wide: float = SIZE.x
var edge: float = EDGE
var inside: float = WIDTH
var narrow: bool = false

var _held: float = -1.0
var _asked: bool = false


static func make(offer: ShopOffer, build: RunBuild, slot: int, icon_color: Color, width: float = SIZE.x) -> ShopCard:
	var card: ShopCard = ShopCard.new()
	card.name = "Offer%d" % (slot + 1)
	card.wide = width
	card.narrow = width < SIZE.x - 1.0
	card.edge = NARROW_EDGE if card.narrow else EDGE
	card.inside = width - card.edge * 2.0
	card.custom_minimum_size = Vector2(width, SIZE.y)
	card.size = card.custom_minimum_size
	if offer == null:
		card.disabled = true
		card.focus_mode = Control.FOCUS_NONE
		Fabric.paper_button(card, Fabric.CLOTH_OFF.darkened(0.45), Fabric.CLOTH_OFF.darkened(0.2))
		var gone: Label = Fabric.ink_label(card.tr(&"SHOP_EMPTY"), 30, Fabric.THREAD)
		gone.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		gone.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		Fabric.put(card, gone, Rect2(Vector2.ZERO, card.size))
		return card
	card._fill(offer, build, slot, icon_color)
	return card


func _fill(offer: ShopOffer, build: RunBuild, slot: int, icon_color: Color) -> void:
	UiStyle.follow_focus(self)
	var picture: float = NARROW_ICON if narrow else ICON
	var icon_box: RewardIcon = RewardIcon.picture_of(offer.icon(), icon_color, offer.rarity, picture)
	Fabric.put(self, icon_box, Rect2(edge, 25.0, picture, picture))
	_write_kind(offer.kind_words(), edge + picture + (9.0 if narrow else 14.0))
	_write_title(offer.title())
	effects = UiStyle.rich(LARGEST, Fabric.INK)
	effects.name = "Effects"
	effects.add_theme_constant_override(&"outline_size", 0)
	effects.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var top: float = (NARROW_TITLE_TOP if narrow else TITLE_TOP) + _title_height + 1.0
	_write_effects(offer.card_lines(build), Vector2(inside, PRICE_TOP - top - PRICE_GAP))
	Fabric.put(self, effects, Rect2(Vector2(edge, top), Vector2(inside, 0.0)))
	price = UiStyle.button("", 34, _price_size(), &"")
	price.name = "Buy%d" % (slot + 1)
	price.pressed.connect(buy_pressed.emit)
	Fabric.put(self, price, Rect2(Vector2(edge, PRICE_TOP), _price_size()))
	padlock = LockButton.make(offer.locked)
	padlock.name = "Lock%d" % (slot + 1)
	padlock.pressed.connect(lock_pressed.emit)
	Fabric.put(self, padlock, Rect2(wide - LockButton.SIDE + (12.0 if narrow else 0.0), 6.0, LockButton.SIDE, LockButton.SIDE))


func _price_size() -> Vector2:
	return Vector2(inside, PRICE_HEIGHT)


## What kind of thing it is, beside the picture. The padlock is beside the first line. On a narrow
## card a line that would be too small to read stays out ("Ver tudo" has it).
func _write_kind(kind: PackedStringArray, left: float) -> void:
	for k: int in kind.size():
		var beside_lock: bool = kind.size() > 1 and (k == 0 or narrow)
		var room: float = wide - left - ((54.0 if narrow else 58.0) if beside_lock else edge)
		var size_now: int = Fabric.font_size_for(kind[k], SMALLEST, room)
		if narrow and size_now < SMALLEST and k > 0:
			continue
		var words: Label = Fabric.ink_label(kind[k], size_now, Fabric.KIND)
		var y: float = (25.0 if k == 0 else 53.0) if narrow else (36.0 if k == 0 else 68.0)
		Fabric.put(self, words, Rect2(left, y if kind.size() > 1 else (40.0 if narrow else 68.0), room, 32.0))


## The text never reaches the price: if it is still too tall at the smallest size, the last thing
## it says that is not a cost stays for the whole text ("Ver tudo").
func _write_effects(lines: Array[EffectLine], room: Vector2) -> void:
	var most: int = NARROW_LINES if narrow else MOST_LINES
	var left_out: bool = false
	while lines.size() > 1 and not _text_fits(lines, room, most):
		var out: int = lines.size() - 1
		while out > 0 and lines[out].mood == EffectLine.Mood.LOSS:
			out -= 1
		lines.remove_at(out)
		left_out = true
	if left_out and lines[-1].mood != EffectLine.Mood.DIM and not lines[-1].words.ends_with(EffectLine.MORE):
		var marked: Array[EffectLine] = lines.duplicate()
		marked[-1] = EffectLine.make(lines[-1].number, lines[-1].words + " " + EffectLine.MORE, lines[-1].mood)
		if _text_fits(marked, room, most):
			lines = marked
	EffectLine.write(effects, lines, LARGEST, SMALLEST, room, true, 1.25 if EffectLine.measure(lines, SMALLEST, inside, 1.25).x < 2.5 else 1.12, most)


func _text_fits(lines: Array[EffectLine], room: Vector2, most: int) -> bool:
	var seen: Vector2 = EffectLine.measure(lines, SMALLEST, room.x, 1.12)
	return seen.y <= room.y and roundi(seen.x) <= most


var _title_lines: int = 1
var _title_height: float = TITLE_LINE


func _write_title(title: String) -> void:
	var size_now: int = Fabric.font_size_for(title, TITLE_SIZE, inside - 4.0)
	_title_lines = 1 if size_now >= SMALLEST else 2
	_title_height = TITLE_LINE if _title_lines == 1 else TITLE_LINE_SMALL * 2.0
	var words: Label = Fabric.ink_label(title, maxi(size_now, SMALLEST))
	words.name = "Title"
	if _title_lines > 1:
		words.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		words.add_theme_constant_override(&"line_spacing", -4)
	words.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	Fabric.put(self, words, Rect2(edge, NARROW_TITLE_TOP if narrow else TITLE_TOP, inside, _title_height))


## [param ring]: the colour around the card; transparent = none.
func paint(ground: Color, ring: Color) -> void:
	Fabric.paper_button(self, ground, Fabric.PAPER_SEAM, ring)


## The price is the button that buys. [param why] = it cannot be bought, and that is written on it.
func set_price(amount: int, can_pay: bool, picked: bool, why: String = "") -> void:
	Fabric.cloth_button(price, Fabric.ORANGE if picked else Fabric.YELLOW, 12.0)
	if why != "":
		price.disabled = true
		price.focus_mode = Control.FOCUS_NONE
		price.text = why
		price.add_theme_font_size_override(&"font_size", Fabric.font_size_for(why, 30, inside - 30.0))
		return
	if amount == 0:
		price.text = tr(&"SHOP_FREE_CARD")
		return
	if not can_pay:
		Fabric.cloth_button(price, Color("e8d9b8"), 12.0)
	Fabric.price_on(price, "", str(amount), 36, Fabric.INK if can_pay else EffectLine.LOSS_DARK, _price_size())


## Nothing left to pay with, but the piggy bank sells on credit. [param asked] = one more touch
## takes it, and the button says what it will cost at the end of the next wave.
func set_credit(amount: int, asked: bool) -> void:
	Fabric.cloth_button(price, Fabric.ORANGE if asked else CREDIT, 12.0)
	for old: Node in price.get_children():
		price.remove_child(old)
		old.queue_free()
	Fabric.price_on(price, tr(&"SHOP_CREDIT_SURE" if asked else &"SHOP_CREDIT"), str(amount), 32, Fabric.INK, _price_size())


## How much cheaper a bargain is, on the corner of its picture (the tag on top may say something else).
func set_discount(percent: int) -> void:
	var note: Panel = Panel.new()
	note.name = "Discount"
	note.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var paper: StyleBoxFlat = UiStyle.flat(BARGAIN, 8)
	paper.border_color = Fabric.INK
	paper.set_border_width_all(3)
	note.add_theme_stylebox_override(&"panel", paper)
	var words: Label = Fabric.ink_label("-%d%%" % percent, SMALLEST)
	words.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	words.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	Fabric.put(note, words, Rect2(Vector2.ZERO, DISCOUNT))
	Fabric.put(self, note, Rect2(Vector2(edge - 4.0, 58.0 if narrow else 74.0), DISCOUNT))


func _tag_size() -> Vector2:
	return Vector2(wide - 6.0 if narrow else inside, TAG_HEIGHT)


func set_tag(what: String, color: Color) -> void:
	tag = what
	var margin: float = 5.0 if narrow else 12.0
	# A plain panel: a container would grow with its text and hide behind the icon and the padlock.
	var plate: Panel = Panel.new()
	plate.name = "Tag"
	plate.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var box: StyleBoxFlat = UiStyle.flat(color, 14)
	box.border_color = Fabric.INK
	box.set_border_width_all(4)
	plate.add_theme_stylebox_override(&"panel", box)
	var words: Label = Fabric.ink_label(what, Fabric.font_size_for(what, SMALLEST, _tag_size().x - margin * 2.0))
	words.name = "Words"
	words.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	words.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	Fabric.put(plate, words, Rect2(margin, (TAG_HEIGHT - TAG_LINE) * 0.5, _tag_size().x - margin * 2.0, TAG_LINE))
	Fabric.put(self, plate, Rect2(Vector2((wide - _tag_size().x) * 0.5, TAG_TOP), _tag_size()))


## A long touch, or the right button.
func _gui_input(event: InputEvent) -> void:
	var click: InputEventMouseButton = event as InputEventMouseButton
	if click == null:
		return
	if click.button_index == MOUSE_BUTTON_RIGHT and click.pressed:
		accept_event()
		full_text_asked.emit()
	elif click.button_index == MOUSE_BUTTON_LEFT:
		_held = 0.0 if click.pressed else -1.0
		if click.pressed:
			_asked = false


func _process(delta: float) -> void:
	if _held < 0.0:
		return
	_held += delta
	if _held >= HOLD_SECONDS:
		_held = -1.0
		_asked = true
		full_text_asked.emit()


## The finger that asked for the text was lifted: that is not a touch on the card.
func was_long() -> bool:
	var out: bool = _asked
	_asked = false
	return out
