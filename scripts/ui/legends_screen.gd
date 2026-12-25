class_name LegendsScreen
extends CanvasLayer
## Caderno de Lendas: the 12 challenges with their progress, what they
## unlock (a silhouette while locked), the weapon evolutions already found and the records; and, on
## its second page, the Remendados (RecipesPage).
## Opened from the title, the pause menu and the end screen. Fully usable with a controller.

signal closed()

const SHOP_CONFIG: ShopConfig = preload("res://data/shop_config.tres")
const COLUMNS: int = 3
const ROW_SIZE: Vector2 = Vector2(690.0, 142.0)
const EVOLUTION_SIZE: Vector2 = Vector2(410.0, 146.0)
const KIND_KEYS: Array[StringName] = [&"KIND_RELIC", &"KIND_WEAPON", &"KIND_GUARDIAN", &"KIND_MODE", &"KIND_LOOK"]
const DONE_BORDER: Color = UiStyle.GOLD
const OPEN_BORDER: Color = Fabric.THREAD
const TAB_SIZE: Vector2 = Vector2(420.0, 78.0)
const TAB_ASLEEP: Color = Color(0.62, 0.6, 0.72)

var _box: VBoxContainer
var _back: Button
## Rows rebuilt by refresh(): the content only.
var _rows: GridContainer
var _found: HBoxContainer
var _records: Label
var _title: Label
var _count: Label
## The two pages and their tabs.
var recipes: RecipesPage
var _stickers: VBoxContainer
var _stickers_tab: Button
var _recipes_tab: Button
var _look_buttons: Dictionary[StringName, Button] = {}


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	layer = 60
	_build()
	visible = false


func open_screen() -> void:
	refresh()
	show_page(false)
	visible = true
	UiStyle.focus(_back)


## The stickers of the challenges, or the Remendados.
func show_page(patchworks: bool) -> void:
	recipes.visible = patchworks
	_stickers.visible = not patchworks
	_stickers_tab.modulate = TAB_ASLEEP if patchworks else Color.WHITE
	_recipes_tab.modulate = Color.WHITE if patchworks else TAB_ASLEEP


func press_tab(patchworks: bool) -> void:
	if visible and recipes.visible != patchworks:
		AudioManager.play_sfx(&"ui_move")
		show_page(patchworks)


func close_screen() -> void:
	if visible:
		visible = false
		closed.emit()


func _unhandled_input(event: InputEvent) -> void:
	if visible and (event.is_action_pressed(&"pause") or event.is_action_pressed(&"ui_cancel")):
		get_viewport().set_input_as_handled()
		AudioManager.play_sfx(&"ui_back")
		close_screen()
	elif visible and (event.is_action_pressed(&"formation_prev") or event.is_action_pressed(&"formation_next")):
		get_viewport().set_input_as_handled()
		press_tab(not recipes.visible)


func _notification(what: int) -> void:
	if what == NOTIFICATION_TRANSLATION_CHANGED and _title != null and visible:
		refresh()


func refresh() -> void:
	for old: Node in _rows.get_children() + _found.get_children():
		old.get_parent().remove_child(old)
		old.queue_free()
	_look_buttons.clear()
	var challenges: ChallengeSet = SaveSystem.CHALLENGES
	recipes.refresh()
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
	var goal: Label = UiStyle.label("%d. %s" % [challenge.number, tr(challenge.goal_key)], 28, Fabric.CREAM)
	goal.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	words.add_child(goal)
	var line: HBoxContainer = HBoxContainer.new()
	line.add_theme_constant_override(&"separation", 12)
	words.add_child(line)
	var bar: ProgressBar = Fabric.bar(DONE_BORDER if done else Fabric.GLOW_WAIT, Vector2(0.0, 18.0))
	bar.max_value = challenge.target
	bar.value = SaveSystem.progress_of(challenge)
	bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	line.add_child(bar)
	line.add_child(UiStyle.label("%d / %d" % [SaveSystem.progress_of(challenge), challenge.target], 25, Fabric.CREAM))
	words.add_child(UiStyle.label(reward_text(challenge, done), 25, DONE_BORDER if done else Fabric.THREAD))
	if done and challenge.is_look():
		var look: StringName = challenge.reward_ids[0]
		var button: Button = Fabric.sewing_button(UiStyle.button(tr(&"LEGENDS_LOOK_ON") if SaveSystem.is_look_on(look) else tr(&"LEGENDS_LOOK_OFF"), 22, Vector2(150.0, 56.0)), 20.0)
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
	words.add_child(UiStyle.label(tr(evolution.evolved.name_key) if found else "???", 27, DONE_BORDER if found else Fabric.THREAD))
	var hint: Label = UiStyle.label(tr(StringName("EVO_HINT_%s" % String(evolution.id).to_upper())), 23, Fabric.THREAD)
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	words.add_child(hint)
	return _panel(row, EVOLUTION_SIZE, DONE_BORDER if found else OPEN_BORDER)


func _panel(content: Control, min_size: Vector2, border: Color) -> PanelContainer:
	var panel: PanelContainer = PanelContainer.new()
	panel.custom_minimum_size = min_size
	panel.add_theme_stylebox_override(&"panel", Fabric.panel(border, Fabric.FELT, 0.0, 18.0))
	panel.add_child(content)
	return panel


func _build() -> void:
	var back: ColorRect = UiStyle.dim()
	back.color = Color(UiStyle.NIGHT, 0.97)
	add_child(back)
	_box = UiStyle.column(10)
	add_child(UiStyle.fit(_box, 16.0))
	var top: HBoxContainer = UiStyle.row(36)
	_box.add_child(top)
	_title = UiStyle.heading("", 64)
	top.add_child(_title)
	_stickers_tab = _tab(&"ALBUM_TAB_STICKERS", false)
	top.add_child(_stickers_tab)
	_recipes_tab = _tab(&"ALBUM_TAB_PATCHWORKS", true)
	top.add_child(_recipes_tab)
	recipes = RecipesPage.new()
	_box.add_child(recipes)
	_stickers = UiStyle.column(10)
	_box.add_child(_stickers)
	var head: HBoxContainer = UiStyle.row(40)
	_stickers.add_child(head)
	_count = UiStyle.label("", 32, UiStyle.GOLD)
	head.add_child(_count)
	_records = UiStyle.label("", 32, Fabric.CREAM)
	head.add_child(_records)
	_rows = GridContainer.new()
	_rows.columns = COLUMNS
	_rows.add_theme_constant_override(&"h_separation", 14)
	_rows.add_theme_constant_override(&"v_separation", 10)
	_stickers.add_child(_rows)
	_stickers.add_child(UiStyle.heading_key(&"LEGENDS_EVOLUTIONS", 36, UiStyle.GOLD))
	_found = UiStyle.row(14)
	_stickers.add_child(_found)
	_back = Fabric.sewing_button(UiStyle.button_key(&"LEGENDS_BACK", 38, Vector2(340.0, 78.0), &"ui_back"))
	_back.name = "Back"
	_back.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_back.pressed.connect(close_screen)
	_box.add_child(_back)


func _tab(key: StringName, patchworks: bool) -> Button:
	var out: Button = Fabric.sewing_button(UiStyle.button_key(key, 38, TAB_SIZE))
	out.name = "Tab_%s" % key
	out.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	out.pressed.connect(press_tab.bind(patchworks))
	return out
