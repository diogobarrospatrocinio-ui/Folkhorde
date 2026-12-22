class_name LevelUpScreen
extends CanvasLayer
## Level-up choice (placeholder UI): 3 cards picked with 1/2/3 (choice_1..3), the mouse or
## the controller (focus + A), one free reroll and "Pular" (+10 Luz). Runs while the game
## is paused (PROCESS_MODE_ALWAYS).

var system: LevelUpSystem

## The light of the level-up shows for a moment before the background gets dark.
const DIM_SECONDS: float = 0.55
const CARD_POP_SECONDS: float = 0.28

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
		var level_text: String = tr(&"LEVELUP_NEW") if card.new_level == 1 else tr(&"LEVELUP_LEVEL") % card.new_level
		var kind_text: String = tr(&"LEVELUP_WEAPON") if card.kind == LevelUpCard.Kind.WEAPON else tr(&"LEVELUP_BOON")
		var kind_line: String = "%s · %s" % [kind_text, level_text]
		if card.kind == LevelUpCard.Kind.EVOLUTION:
			kind_line = tr(&"LEVELUP_EVOLUTION") % tr(card.evolution.weapon.name_key)
		var text: String = "%d\n%s\n%s\n\n%s" % [k + 1, tr(card.name_key()), kind_line, tr(card.description_key())]
		var b: Button = UiStyle.button(text, 24, Vector2(330.0, 300.0))
		b.name = "Card%d" % (k + 1)
		b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		var normal: StyleBoxFlat = UiStyle.panel_style(card.color())
		if card.kind == LevelUpCard.Kind.EVOLUTION:
			# The golden card: filled with gold and a thick border.
			normal.bg_color = Color(0.36, 0.25, 0.05, 0.97)
			normal.set_border_width_all(6)
		b.add_theme_stylebox_override(&"normal", normal)
		var focus: StyleBoxFlat = UiStyle.panel_style(Color.WHITE)
		focus.bg_color = Color(0.2, 0.16, 0.28, 0.95)
		b.add_theme_stylebox_override(&"focus", focus)
		b.add_theme_stylebox_override(&"hover", focus)
		b.pressed.connect(choose.bind(k))
		_cards_box.add_child(b)
		_card_buttons.append(b)
	_reroll.text = tr(&"LEVELUP_REROLL") % system.rerolls_left
	_reroll.disabled = system.rerolls_left <= 0
	_skip.text = tr(&"LEVELUP_SKIP") % system.config.skip_luz
	_play_opening(not visible)
	visible = true
	if not _card_buttons.is_empty():
		_card_buttons[0].grab_focus.call_deferred()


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
	var center: CenterContainer = CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	var box: VBoxContainer = VBoxContainer.new()
	box.add_theme_constant_override(&"separation", 22)
	center.add_child(box)
	_title = UiStyle.label("", 56, Color(1.0, 0.85, 0.4))
	_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(_title)
	var hint: Label = UiStyle.label(tr(&"LEVELUP_HINT"), 22, Color(0.85, 0.85, 0.95))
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
	_reroll = UiStyle.button("", 26, Vector2(320.0, 60.0))
	_reroll.name = "Reroll"
	_reroll.pressed.connect(press_reroll)
	row.add_child(_reroll)
	_skip = UiStyle.button("", 26, Vector2(320.0, 60.0))
	_skip.name = "Skip"
	_skip.pressed.connect(press_skip)
	row.add_child(_skip)
	_sparks = UiSparks.new()
	_sparks.name = "Sparks"
	add_child(_sparks)
