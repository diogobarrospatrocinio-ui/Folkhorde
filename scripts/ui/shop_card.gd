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
const ICON: float = 92.0
const WIDTH: float = SIZE.x - EDGE * 2.0
const TITLE_TOP: float = 122.0
const TITLE_SIZE: int = 30
const TITLE_LINE: float = 38.0
## No text of the shop is smaller than this: 12 pixels on a phone of 844×390.
const SMALLEST: int = 24
const LARGEST: int = 26
const MOST_LINES: int = 3
const PRICE_SIZE: Vector2 = Vector2(270.0, 88.0)
const PRICE_TOP: float = 266.0
## The tag ends above the icon and the circle of the padlock.
const TAG_SIZE: Vector2 = Vector2(270.0, 38.0)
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

var _held: float = -1.0
var _asked: bool = false


static func make(offer: ShopOffer, build: RunBuild, slot: int, icon_color: Color) -> ShopCard:
	var card: ShopCard = ShopCard.new()
	card.name = "Offer%d" % (slot + 1)
	card.custom_minimum_size = SIZE
	card.size = SIZE
	if offer == null:
		card.disabled = true
		card.focus_mode = Control.FOCUS_NONE
		Fabric.paper_button(card, Fabric.CLOTH_OFF.darkened(0.45), Fabric.CLOTH_OFF.darkened(0.2))
		var gone: Label = Fabric.ink_label(card.tr(&"SHOP_EMPTY"), 30, Fabric.THREAD)
		gone.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		gone.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		Fabric.put(card, gone, Rect2(Vector2.ZERO, SIZE))
		return card
	card._fill(offer, build, slot, icon_color)
	return card


func _fill(offer: ShopOffer, build: RunBuild, slot: int, icon_color: Color) -> void:
	UiStyle.follow_focus(self)
	var icon_box: RewardIcon = RewardIcon.picture_of(offer.icon(), icon_color, offer.rarity, ICON)
	Fabric.put(self, icon_box, Rect2(EDGE, 28.0, ICON, ICON))
	var lines: Array[EffectLine] = offer.card_lines(build)
	var kind: PackedStringArray = offer.kind_words()
	for k: int in kind.size():
		# The first line is short: the padlock is beside it.
		var room: float = 112.0 if k == 0 and kind.size() > 1 else 158.0
		var words: Label = Fabric.ink_label(kind[k], Fabric.font_size_for(kind[k], SMALLEST, room), Fabric.KIND)
		Fabric.put(self, words, Rect2(EDGE + ICON + 14.0, (42.0 if k == 0 else 74.0) if kind.size() > 1 else 74.0, room, 32.0))
	_write_title(offer.title())
	effects = UiStyle.rich(LARGEST, Fabric.INK)
	effects.name = "Effects"
	effects.add_theme_constant_override(&"outline_size", 0)
	effects.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var top: float = TITLE_TOP + TITLE_LINE * float(_title_lines) + 2.0
	var room_left: Vector2 = Vector2(WIDTH, PRICE_TOP - top - 4.0)
	EffectLine.write(effects, lines, LARGEST, SMALLEST, room_left, true, 1.25 if EffectLine.measure(lines, SMALLEST, WIDTH, 1.25).x < 2.5 else 1.12, MOST_LINES)
	Fabric.put(self, effects, Rect2(Vector2(EDGE, top), Vector2(WIDTH, 0.0)))
	price = UiStyle.button("", 34, PRICE_SIZE, &"")
	price.name = "Buy%d" % (slot + 1)
	price.pressed.connect(buy_pressed.emit)
	Fabric.put(self, price, Rect2(EDGE, PRICE_TOP, PRICE_SIZE.x, PRICE_SIZE.y))
	padlock = LockButton.make(offer.locked)
	padlock.name = "Lock%d" % (slot + 1)
	padlock.pressed.connect(lock_pressed.emit)
	Fabric.put(self, padlock, Rect2(SIZE.x - LockButton.SIDE, 6.0, LockButton.SIDE, LockButton.SIDE))


var _title_lines: int = 1


func _write_title(title: String) -> void:
	var size_now: int = Fabric.font_size_for(title, TITLE_SIZE, WIDTH - 4.0)
	_title_lines = 1 if size_now >= SMALLEST else 2
	var words: Label = Fabric.ink_label(title, maxi(size_now, SMALLEST))
	words.name = "Title"
	if _title_lines > 1:
		words.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		words.add_theme_constant_override(&"line_spacing", -4)
	words.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	Fabric.put(self, words, Rect2(EDGE, TITLE_TOP, WIDTH, TITLE_LINE * float(_title_lines)))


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
		price.add_theme_font_size_override(&"font_size", Fabric.font_size_for(why, 30, PRICE_SIZE.x - 30.0))
		return
	if amount == 0:
		price.text = tr(&"SHOP_FREE_CARD")
		return
	if not can_pay:
		Fabric.cloth_button(price, Color("e8d9b8"), 12.0)
	Fabric.price_on(price, "", str(amount), 36, Fabric.INK if can_pay else EffectLine.LOSS_DARK, PRICE_SIZE)


## Nothing left to pay with, but the piggy bank sells on credit. [param asked] = one more touch
## takes it, and the button says what it will cost at the end of the next wave.
func set_credit(amount: int, asked: bool) -> void:
	Fabric.cloth_button(price, Fabric.ORANGE if asked else CREDIT, 12.0)
	for old: Node in price.get_children():
		price.remove_child(old)
		old.queue_free()
	Fabric.price_on(price, tr(&"SHOP_CREDIT_SURE" if asked else &"SHOP_CREDIT"), str(amount), 32, Fabric.INK, PRICE_SIZE)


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
	Fabric.put(self, note, Rect2(Vector2(EDGE - 4.0, 82.0), DISCOUNT))


func set_tag(what: String, color: Color) -> void:
	tag = what
	# A plain panel: a container would grow with its text and hide behind the icon and the padlock.
	var plate: Panel = Panel.new()
	plate.name = "Tag"
	plate.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var box: StyleBoxFlat = UiStyle.flat(color, 14)
	box.border_color = Fabric.INK
	box.set_border_width_all(4)
	plate.add_theme_stylebox_override(&"panel", box)
	var words: Label = Fabric.ink_label(what, Fabric.font_size_for(what, SMALLEST, TAG_SIZE.x - 24.0))
	words.name = "Words"
	words.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	words.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	Fabric.put(plate, words, Rect2(12.0, (TAG_SIZE.y - TAG_LINE) * 0.5, TAG_SIZE.x - 24.0, TAG_LINE))
	Fabric.put(self, plate, Rect2(Vector2((SIZE.x - TAG_SIZE.x) * 0.5, TAG_TOP), TAG_SIZE))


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
