class_name LevelUpScreen
extends CanvasLayer
## Level-up choice: 3 cards picked with 1/2/3 (choice_1..3), the mouse or
## the controller (focus + A), one free reroll and "Pular" (+10 Luz). Runs while the game
## is paused (PROCESS_MODE_ALWAYS).

var system: LevelUpSystem

## The light of the level-up shows for a moment before the background gets dark.
const SHOP_CONFIG: ShopConfig = preload("res://data/shop_config.tres")
const DIM_SECONDS: float = 0.55
const CARD_POP_SECONDS: float = 0.28
const CARD_SIZE: Vector2 = Vector2(400.0, 440.0)
const ICON_SIDE: float = 128.0
const GOLDEN_FELT: Color = Color(0.42, 0.29, 0.08)

var _dim: ColorRect
var _sparks: UiSparks
var _open_tween: Tween
var _title: Label
var _cards_box: HBoxContainer
var _card_buttons: Array[Button] = []
var _reroll: Button
var _skip: Button


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build()
	visible = false


func setup(level_up: LevelUpSystem) -> void:
	system = level_up
	system.choice_needed.connect(show_cards)
	system.choices_done.connect(hide_screen)


func show_cards(cards: Array[LevelUpCard]) -> void:
	for b: Button in _card_buttons:
		b.queue_free()
	_card_buttons.clear()
	_title.text = tr(&"LEVELUP_TITLE") % (system.level - system.pending + 1)
	for k: int in cards.size():
		var card: LevelUpCard = cards[k]
		var b: Button = _make_card(card, k)
		b.pressed.connect(choose.bind(k))
		_cards_box.add_child(b)
		_card_buttons.append(b)
	_reroll.text = tr(&"LEVELUP_REROLL") % system.rerolls_left
	_reroll.disabled = system.rerolls_left <= 0
	_skip.text = tr(&"LEVELUP_SKIP") % system.config.skip_luz
	_play_opening(not visible)
	visible = true
	if not _card_buttons.is_empty():
		UiStyle.focus(_card_buttons[0])


## A card: its picture, name, what it is (new, level, evolution) and what it does, in the
## colour of its level. The golden card of an evolution is filled with gold.
func _make_card(card: LevelUpCard, index: int) -> Button:
	var golden: bool = card.kind == LevelUpCard.Kind.EVOLUTION
	var b: Button = UiStyle.button("", 24, CARD_SIZE, &"")
	b.name = "Card%d" % (index + 1)
	var look: int = system.config.card_look(card)
	var color: Color = SHOP_CONFIG.rarity_color(look)
	Fabric.card_button(b, color, GOLDEN_FELT if golden else Fabric.FELT)
	var box: VBoxContainer = UiStyle.column(8, BoxContainer.ALIGNMENT_BEGIN)
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 24)
	b.add_child(box)
	var icon: RewardIcon = RewardIcon.picture_of(card.icon(), color, look, ICON_SIDE)
	icon.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	box.add_child(icon)
	var kind_line: String = tr(&"LEVELUP_ATTRIBUTE") if card.kind == LevelUpCard.Kind.ATTRIBUTE else "%s · %s" % [tr(&"LEVELUP_BOON"),
		tr(&"LEVELUP_NEW") if card.new_level == 1 else tr(&"LEVELUP_LEVEL") % card.new_level]
	if golden:
		kind_line = tr(&"LEVELUP_EVOLUTION") % tr(card.evolution.weapon.name_key)
	for line: Array in [[tr(card.name_key()), 33, UiStyle.BONE], [kind_line, 23, color.lightened(0.15)]]:
		var words: Label = UiStyle.label(line[0] as String, line[1] as int, line[2] as Color)
		words.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		words.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		box.add_child(words)
	var text: RichTextLabel = UiStyle.rich(26)
	text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	text.text = describe(card)
	box.add_child(text)
	var number: Label = UiStyle.label(str(index + 1), 26, UiStyle.MUTED)
	number.position = Vector2(30.0, 22.0)
	b.add_child(number)
	return b


## The background darkens (only when the screen opens) and the cards jump in, one by one.
func _play_opening(first: bool) -> void:
	if _open_tween != null:
		_open_tween.kill()
	_open_tween = create_tween().set_parallel(true)
	_open_tween.set_ignore_time_scale(true)
	if first:
		_dim.modulate.a = 0.0
		_open_tween.tween_property(_dim, ^"modulate:a", 1.0, DIM_SECONDS)
	else:
		_dim.modulate.a = 1.0
	for k: int in _card_buttons.size():
		var card: Button = _card_buttons[k]
		card.pivot_offset = card.custom_minimum_size * 0.5
		card.scale = Vector2(0.7, 0.7)
		_open_tween.tween_property(card, ^"scale", Vector2.ONE, CARD_POP_SECONDS).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT).set_delay(0.05 * float(k))


func hide_screen() -> void:
	visible = false


func choose(index: int) -> void:
	if system != null and visible:
		if index < _card_buttons.size():
			AudioManager.play_sfx(&"shop", 1.15)
			_sparks.burst_on(_card_buttons[index], Color(0.6, 0.95, 1.0), 20)
		system.choose(index)


func press_reroll() -> void:
	if system != null and visible:
		system.reroll()


func press_skip() -> void:
	if system != null and visible:
		system.skip()


func card_count() -> int:
	return _card_buttons.size()


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	for k: int in 3:
		if event.is_action_pressed(StringName("choice_%d" % (k + 1))):
			choose(k)
			get_viewport().set_input_as_handled()
			return


func _build() -> void:
	_dim = UiStyle.dim()
	add_child(_dim)
	var box: VBoxContainer = UiStyle.column(22)
	add_child(UiStyle.fit(box))
	_title = UiStyle.heading("", 84)
	box.add_child(_title)
	var hint: Label = UiStyle.label_key(&"LEVELUP_HINT", 25, UiStyle.MUTED)
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(hint)
	_cards_box = HBoxContainer.new()
	_cards_box.add_theme_constant_override(&"separation", 24)
	_cards_box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_child(_cards_box)
	var row: HBoxContainer = HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override(&"separation", 24)
	box.add_child(row)
	_reroll = UiStyle.button("", 27, Vector2(380.0, 64.0))
	_reroll.name = "Reroll"
	Fabric.sewing_button(_reroll)
	_reroll.pressed.connect(press_reroll)
	row.add_child(_reroll)
	_skip = UiStyle.button("", 27, Vector2(340.0, 64.0), &"ui_back")
	_skip.name = "Skip"
	Fabric.with_scraps(Fabric.sewing_button(_skip))
	_skip.pressed.connect(press_skip)
	row.add_child(_skip)
	_sparks = UiSparks.new()
	_sparks.name = "Sparks"
	add_child(_sparks)


## What one more level brings, and how much of it there will be.
func describe(card: LevelUpCard) -> String:
	if card.kind == LevelUpCard.Kind.EVOLUTION:
		return tr(card.description_key())
	var lines: PackedStringArray = StatText.rich_lines(card.modifiers())
	if card.description_key() != &"":
		lines.append(tr(card.description_key()))
	if card.new_level > 1 and not card.modifiers().is_empty():
		for modifier: StatModifierData in card.modifiers():
			lines.append(StatText.paint(tr(&"LEVELUP_TOTAL") % StatText.line(modifier, float(card.new_level)), UiStyle.MUTED))
	return "\n".join(lines)
