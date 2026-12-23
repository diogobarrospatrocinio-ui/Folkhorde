class_name LegendsScreen
extends CanvasLayer
## Caderno de Lendas: the 12 challenges with their progress, what they
## unlock (a silhouette while locked), the weapon evolutions already found and the records.
## Opened from the title, the pause menu and the end screen. Fully usable with a controller.

signal closed()

const SHOP_CONFIG: ShopConfig = preload("res://data/shop_config.tres")
const COLUMNS: int = 2
const ROW_SIZE: Vector2 = Vector2(880.0, 104.0)
const EVOLUTION_SIZE: Vector2 = Vector2(343.0, 118.0)
const KIND_KEYS: Array[StringName] = [&"KIND_RELIC", &"KIND_WEAPON", &"KIND_GUARDIAN", &"KIND_MODE", &"KIND_LOOK"]
const DONE_BORDER: Color = UiStyle.GOLD
const OPEN_BORDER: Color = UiStyle.EDGE

var _box: VBoxContainer
var _back: Button
## Rows rebuilt by refresh(): the content only.
var _rows: GridContainer
var _found: HBoxContainer
var _records: Label
var _title: Label
var _count: Label
var _look_buttons: Dictionary[StringName, Button] = {}


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	layer = 60
	_build()
	visible = false


func open_screen() -> void:
	refresh()
	visible = true
	UiStyle.focus(_back)


func close_screen() -> void:
	if visible:
		visible = false
		closed.emit()


func _unhandled_input(event: InputEvent) -> void:
	if visible and (event.is_action_pressed(&"pause") or event.is_action_pressed(&"ui_cancel")):
		get_viewport().set_input_as_handled()
		AudioManager.play_sfx(&"ui_back")
		close_screen()


func _notification(what: int) -> void:
	if what == NOTIFICATION_TRANSLATION_CHANGED and _title != null and visible:
		refresh()


func refresh() -> void:
	for old: Node in _rows.get_children() + _found.get_children():
		old.get_parent().remove_child(old)
		old.queue_free()
	_look_buttons.clear()
	var challenges: ChallengeSet = SaveSystem.CHALLENGES
	_title.text = tr(&"LEGENDS_TITLE")
	_count.text = tr(&"LEGENDS_COUNT") % [SaveSystem.done_count(), challenges.challenges.size()]
	_records.text = tr(&"LEGENDS_RECORDS") % [SaveSystem.record("max_force"), SaveSystem.record("biggest_purification"),
		SaveSystem.record("best_wave"), SaveSystem.record("wins"), SaveSystem.record("runs")]
	for challenge: ChallengeData in challenges.challenges:
		_rows.add_child(_challenge_row(challenge))
	for evolution: EvolutionData in challenges.evolutions:
		_found.add_child(_evolution_card(evolution))


## What the row of [param challenge] says it unlocks.
static func reward_text(challenge: ChallengeData, done: bool) -> String:
	var kind: String = TranslationServer.translate(KIND_KEYS[challenge.reward_kind])
	if not done:
		return TranslationServer.translate(&"LEGENDS_LOCKED") % kind
	var text: String = TranslationServer.translate(&"LEGENDS_UNLOCKED") % [kind, TranslationServer.translate(challenge.reward_name_key)]
	return text


func row_count() -> int:
	return _rows.get_child_count()


## Switches a look on or off (its button; tests).
func press_look(look: StringName) -> void:
	SaveSystem.set_look(look, not SaveSystem.is_look_on(look))
	_look_buttons[look].text = tr(&"LEGENDS_LOOK_ON") if SaveSystem.is_look_on(look) else tr(&"LEGENDS_LOOK_OFF")


func _challenge_row(challenge: ChallengeData) -> PanelContainer:
	var done: bool = SaveSystem.is_done(challenge.id)
	var row: HBoxContainer = HBoxContainer.new()
	row.add_theme_constant_override(&"separation", 16)
	var icon: RewardIcon = RewardIcon.make(challenge.reward_kind as int as RewardIcon.Shape, not done, 72.0)
	icon.picture = challenge.reward_icon()
	if icon.picture != null:
		icon.rank = challenge.reward_rarity()
		icon.tint = SHOP_CONFIG.rarity_color(icon.rank)
	row.add_child(icon)
	var words: VBoxContainer = VBoxContainer.new()
	words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	words.alignment = BoxContainer.ALIGNMENT_CENTER
	words.add_theme_constant_override(&"separation", 4)
	row.add_child(words)
	words.add_child(UiStyle.label("%d. %s" % [challenge.number, tr(challenge.goal_key)], 23, UiStyle.BONE))
	var line: HBoxContainer = HBoxContainer.new()
	line.add_theme_constant_override(&"separation", 12)
	words.add_child(line)
	var bar: ProgressBar = ProgressBar.new()
	bar.max_value = challenge.target
	bar.value = SaveSystem.progress_of(challenge)
	bar.show_percentage = false
	bar.custom_minimum_size = Vector2(0.0, 14.0)
	bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	bar.add_theme_stylebox_override(&"fill", UiStyle.flat(DONE_BORDER if done else Color(0.62, 0.45, 0.9)))
	line.add_child(bar)
	line.add_child(UiStyle.label("%d / %d" % [SaveSystem.progress_of(challenge), challenge.target], 18, UiStyle.BONE))
	words.add_child(UiStyle.label(reward_text(challenge, done), 19, DONE_BORDER if done else UiStyle.MUTED))
	if done and challenge.is_look():
		var look: StringName = challenge.reward_ids[0]
		var button: Button = UiStyle.button(tr(&"LEGENDS_LOOK_ON") if SaveSystem.is_look_on(look) else tr(&"LEGENDS_LOOK_OFF"), 20, Vector2(140.0, 48.0))
		button.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		button.pressed.connect(press_look.bind(look))
		row.add_child(button)
		_look_buttons[look] = button
	return _panel(row, ROW_SIZE, DONE_BORDER if done else OPEN_BORDER)


## A silhouette with a riddle until the evolution is done once.
func _evolution_card(evolution: EvolutionData) -> PanelContainer:
	var found: bool = SaveSystem.has_found(evolution.id)
	var row: HBoxContainer = HBoxContainer.new()
	row.add_theme_constant_override(&"separation", 12)
	var icon: RewardIcon = RewardIcon.make(RewardIcon.Shape.EVOLUTION, not found, 64.0)
	icon.picture = evolution.evolved.icon
	icon.rank = RelicData.Rarity.LEGENDARY
	icon.tint = SHOP_CONFIG.rarity_color(icon.rank)
	row.add_child(icon)
	var words: VBoxContainer = VBoxContainer.new()
	words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	words.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_child(words)
	words.add_child(UiStyle.label(tr(evolution.evolved.name_key) if found else "???", 20, DONE_BORDER if found else UiStyle.MUTED))
	var hint: Label = UiStyle.label(tr(StringName("EVO_HINT_%s" % String(evolution.id).to_upper())), 17, UiStyle.MUTED)
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	words.add_child(hint)
	return _panel(row, EVOLUTION_SIZE, DONE_BORDER if found else OPEN_BORDER)


func _panel(content: Control, min_size: Vector2, border: Color) -> PanelContainer:
	var panel: PanelContainer = PanelContainer.new()
	panel.custom_minimum_size = min_size
	var style: StyleBoxFlat = UiStyle.panel_style(border)
	style.set_border_width_all(2)
	style.set_content_margin_all(10)
	panel.add_theme_stylebox_override(&"panel", style)
	panel.add_child(content)
	return panel


func _build() -> void:
	var back: ColorRect = UiStyle.dim()
	back.color = Color(UiStyle.NIGHT, 0.97)
	add_child(back)
	_box = UiStyle.column(10)
	add_child(UiStyle.fit(_box, 16.0))
	_title = UiStyle.heading("", 64)
	_box.add_child(_title)
	var head: HBoxContainer = UiStyle.row(40)
	_box.add_child(head)
	_count = UiStyle.label("", 25, UiStyle.VIOLET)
	head.add_child(_count)
	_records = UiStyle.label("", 25, UiStyle.BONE)
	head.add_child(_records)
	_rows = GridContainer.new()
	_rows.columns = COLUMNS
	_rows.add_theme_constant_override(&"h_separation", 14)
	_rows.add_theme_constant_override(&"v_separation", 10)
	_box.add_child(_rows)
	_box.add_child(UiStyle.heading_key(&"LEGENDS_EVOLUTIONS", 34, UiStyle.VIOLET))
	_found = UiStyle.row(14)
	_box.add_child(_found)
	_back = UiStyle.button_key(&"LEGENDS_BACK", 28, Vector2(340.0, 60.0), &"ui_back")
	_back.name = "Back"
	_back.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_back.pressed.connect(close_screen)
	_box.add_child(_back)
