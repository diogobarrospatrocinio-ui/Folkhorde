class_name OptionsPage
extends Control
## The page that "Trocar" opens in the choice of the sock: every weapon, Truque, Badalada or Noite
## there is, also the ones still locked, with what unlocks them. Touching one chooses it and
## writes its whole rule below; touching it again goes back.

signal picked(item: Variant)
signal closed()

const TOP: float = 104.0
const GAP: float = 10.0
const ROW: float = 118.0
const COLUMN: float = 807.0
## Three options or less go one below the other.
const ONE_COLUMN: int = 3
const ICON: float = 88.0
const RULE_TOP: float = 616.0
const RULE_ROOM: Vector2 = Vector2(1572.0, 118.0)
const RULE_SIZE: int = 30


## One line of the list.
class Option:
	extends RefCounted
	var item: Variant
	var id: StringName = &""
	var icon: Texture2D
	var title: String = ""
	var texts: PackedStringArray = PackedStringArray()
	## BBCode, written in the panel below.
	var rule: String = ""
	var open: bool = true
	var chosen: bool = false


var options: Array[Option] = []

var _page: Control
var _title: Label
var _list: Control
var _rule: RichTextLabel
var _back: Button
var _cards: Array[Button] = []
var _told: int = -1


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(Fabric.night())
	_page = Control.new()
	_page.custom_minimum_size = ShopScreen.PAGE
	var fit: FitBox = UiStyle.fit(_page, 0.0)
	fit.grow = ShopScreen.GROW
	add_child(fit)
	_title = UiStyle.heading("", 58)
	Fabric.put(_page, _title, Rect2(380.0, 14.0, 928.0, 76.0))
	_back = Fabric.cloth_button(UiStyle.button_key(&"LEGENDS_BACK", 32, Vector2.ZERO, &"ui_back"))
	_back.name = "OptionsBack"
	_back.pressed.connect(close)
	Fabric.put(_page, _back, Rect2(ShopScreen.EDGE, 8.0, 180.0, 88.0))
	_list = Control.new()
	_list.name = "Options"
	_list.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_page.add_child(_list)
	var panel: Panel = Panel.new()
	panel.name = "RulePanel"
	panel.add_theme_stylebox_override(&"panel", Fabric.quiet_panel())
	Fabric.put(_page, panel, Rect2(ShopScreen.EDGE, RULE_TOP, ShopScreen.PAGE_WIDTH, 146.0))
	_rule = UiStyle.rich(RULE_SIZE, Fabric.CREAM)
	_rule.name = "Rule"
	_rule.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_rule.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	Fabric.put(panel, _rule, Rect2(28.0, 14.0, RULE_ROOM.x, RULE_ROOM.y))
	visible = false


func open(title: String, list: Array[Option]) -> void:
	visible = true
	_title.add_theme_font_size_override(&"font_size", 58)
	_title.text = title
	options = list
	for old: Button in _cards:
		_list.remove_child(old)
		old.queue_free()
	_cards.clear()
	var columns: int = 1 if options.size() <= ONE_COLUMN else 2
	var left: float = ShopScreen.EDGE if columns == 2 else (ShopScreen.PAGE.x - COLUMN) * 0.5
	var chosen: int = 0
	for k: int in options.size():
		var option: Option = options[k]
		var card: PickCard = PickCard.make(Vector2(COLUMN, ROW), ICON)
		card.name = "Pick_%s" % option.id
		card.write(option.icon, "", option.title, option.texts, "", not option.open)
		card.frame(option.chosen, false)
		card.position = Vector2(left + (COLUMN + ShopScreen.PAGE_WIDTH - COLUMN * 2.0) * float(k % columns), TOP + (ROW + GAP) * floorf(float(k) / float(columns)))
		card.focus_entered.connect(tell.bind(k))
		card.pressed.connect(press.bind(k))
		_list.add_child(card)
		_cards.append(card)
		if option.chosen:
			chosen = k
	tell(chosen)
	UiStyle.focus(_cards[chosen])


func close() -> void:
	if visible:
		visible = false
		closed.emit()


func buttons() -> Array[Button]:
	return _cards


## Chooses an option that is open; the one already chosen goes back to the sock.
func press(k: int) -> void:
	tell(k)
	if not options[k].open:
		return
	if options[k].chosen:
		close()
		return
	for other: int in options.size():
		options[other].chosen = other == k
		(_cards[other] as PickCard).frame(other == k, false)
	picked.emit(options[k].item)


## Writes the whole rule of an option.
func tell(k: int) -> void:
	_told = k
	Fabric.fill_rich(_rule, options[k].rule, RULE_SIZE, PickCard.SMALLEST, RULE_ROOM)


## What the panel tells now (tests, pictures).
func told_text() -> String:
	return "%s\n%s" % [options[_told].title, _rule.get_parsed_text()]
