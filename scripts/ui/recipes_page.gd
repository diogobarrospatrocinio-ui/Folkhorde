class_name RecipesPage
extends GridContainer
## The page of the Remendados in the album: one felt card per recipe. A recipe never sewn shows a
## silhouette and a hint; after the first time, its two toys and its power. The last card is the
## prize of the whole page, a look for the crew.

const ACROSS: int = 4
const CARD: Vector2 = Vector2(548.0, 366.0)
const PICTURE: float = 176.0
const TOY: float = 66.0
const NAME_TEXT: int = 38
const TEXT: int = 32
const SMALLEST: int = 24
const EDGE: float = 24.0
const GAP: int = 8
const TEXT_ROOM: Vector2 = Vector2(496.0, 122.0)

var look_button: Button


func _init() -> void:
	name = "Recipes"
	columns = ACROSS
	add_theme_constant_override(&"h_separation", 14)
	add_theme_constant_override(&"v_separation", 14)


func refresh() -> void:
	for old: Node in get_children():
		remove_child(old)
		old.queue_free()
	look_button = null
	for recipe: PatchworkData in SaveSystem.PATCHWORKS.recipes:
		add_child(_recipe_card(recipe))
	add_child(_prize_card())


## Switches the look of the crew on or off.
func press_look() -> void:
	SaveSystem.set_look(SaveSystem.LOOK_PATCHES, not SaveSystem.is_look_on(SaveSystem.LOOK_PATCHES))
	_write_look()


func _recipe_card(recipe: PatchworkData) -> PanelContainer:
	var known: bool = SaveSystem.knows_recipe(recipe.id)
	var picture: TextureRect = Fabric.image(recipe.icon, PICTURE)
	var toys: HBoxContainer = UiStyle.row(8)
	if known:
		toys.add_child(Fabric.image(recipe.toy_a.hud_icon, TOY))
		toys.add_child(UiStyle.label("+", 44, SewingTable.GOLD))
		toys.add_child(Fabric.image(recipe.toy_b.hud_icon, TOY))
	else:
		picture.modulate = SewingSlot.SILHOUETTE
		toys.add_child(UiStyle.label(tr(&"SEW_FROM_WAVE") % recipe.first_wave, 34, SewingTable.GOLD))
	var text: String = recipe_text(recipe, known)
	return _card(recipe.id, picture, tr(recipe.name_key) if known else tr(&"SEW_MYSTERY"), toys, text, known)


## Its power, or the hint of a recipe that was never made.
static func recipe_text(recipe: PatchworkData, known: bool) -> String:
	if not known:
		return TranslationServer.translate(&"SEW_HINT") % TranslationServer.translate(recipe.hint_key)
	return "\n".join(recipe.texts(1))


func _prize_card() -> PanelContainer:
	var full: bool = SaveSystem.all_recipes()
	var all: int = SaveSystem.PATCHWORKS.recipes.size()
	var icon: RewardIcon = RewardIcon.make(RewardIcon.Shape.LOOK, not full, PICTURE * 0.8)
	icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var side: VBoxContainer = UiStyle.column(10)
	if full:
		look_button = Fabric.sewing_button(UiStyle.button("", 34, Vector2(230.0, 76.0)), 26.0)
		look_button.name = "PatchLook"
		look_button.pressed.connect(press_look)
		side.add_child(look_button)
		_write_look()
	else:
		var bar: ProgressBar = Fabric.bar(Fabric.GLOW_WAIT, Vector2(230.0, 22.0))
		bar.max_value = all
		bar.value = SaveSystem.recipes_known()
		side.add_child(bar)
		var count: Label = UiStyle.label("%d / %d" % [SaveSystem.recipes_known(), all], 36, Fabric.CREAM)
		count.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		side.add_child(count)
	return _card(&"prize", icon, tr(&"LOOK_TURMA_COSTURADA") if full else "???", side, tr(&"ALBUM_PRIZE_DONE" if full else &"ALBUM_PRIZE"), full)


func _write_look() -> void:
	look_button.text = tr(&"LEGENDS_LOOK_ON") if SaveSystem.is_look_on(SaveSystem.LOOK_PATCHES) else tr(&"LEGENDS_LOOK_OFF")


func _card(id: StringName, picture: Control, title: String, beside: Control, text: String, bright: bool) -> PanelContainer:
	var panel: PanelContainer = PanelContainer.new()
	panel.name = "Recipe_%s" % id
	panel.custom_minimum_size = CARD
	panel.add_theme_stylebox_override(&"panel", Fabric.panel(UiStyle.GOLD if bright else Fabric.THREAD, Fabric.FELT, 0.0, EDGE))
	var page: VBoxContainer = UiStyle.column(GAP, BoxContainer.ALIGNMENT_BEGIN)
	panel.add_child(page)
	var top: HBoxContainer = UiStyle.row(20)
	page.add_child(top)
	top.add_child(picture)
	var words: VBoxContainer = UiStyle.column(10)
	words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(words)
	var name_room: Vector2 = Vector2(TEXT_ROOM.x - PICTURE - 20.0, 96.0)
	var called: Label = UiStyle.label("", NAME_TEXT, UiStyle.GOLD if bright else Fabric.THREAD)
	called.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	called.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	called.custom_minimum_size.x = name_room.x
	Fabric.fill_label(called, title, NAME_TEXT, SMALLEST, name_room)
	words.add_child(called)
	words.add_child(beside)
	var rule: RichTextLabel = UiStyle.rich(TEXT, Fabric.CREAM)
	rule.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	rule.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	rule.custom_minimum_size.x = TEXT_ROOM.x
	Fabric.fill_rich(rule, text, TEXT, SMALLEST, TEXT_ROOM)
	page.add_child(rule)
	return panel
