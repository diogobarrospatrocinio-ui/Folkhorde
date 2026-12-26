class_name DoorScreen
extends CanvasLayer
## Two doors to the next wave (DoorCard): the player opens one of them. Touch, mouse, 1 / 2 or the
## controller. Runs while the game is paused.

signal chosen(door: WaveDoor)

var doors: Array[WaveDoor] = []

var _title: Label
var _box: HBoxContainer
var _cards: Array[DoorCard] = []


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	layer = 40
	add_child(Fabric.night())
	var box: VBoxContainer = UiStyle.column(8)
	box.custom_minimum_size = ShopScreen.PAGE
	var fit: FitBox = UiStyle.fit(box, 0.0)
	fit.grow = ShopScreen.GROW
	add_child(fit)
	_title = UiStyle.heading("", 66)
	box.add_child(_title)
	var hint: Label = UiStyle.label_key(&"DOOR_HINT", 30, Fabric.CREAM)
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(hint)
	_box = UiStyle.row(60)
	box.add_child(_box)
	visible = false


func open_for(pair: Array[WaveDoor], wave: int, patchworks: PatchworkSystem) -> void:
	doors = pair
	_title.text = tr(&"DOOR_TITLE") % wave
	for old: DoorCard in _cards:
		_box.remove_child(old)
		old.queue_free()
	_cards.clear()
	for k: int in doors.size():
		var missing: bool = false
		for toy: UnitData in doors[k].toys:
			missing = missing or (patchworks != null and patchworks.would_complete(toy, wave))
		var card: DoorCard = DoorCard.make(doors[k], k, missing)
		card.pressed.connect(choose.bind(k))
		_box.add_child(card)
		_cards.append(card)
	visible = true
	AudioManager.play_sfx(&"toy_drop")
	UiStyle.focus(_cards[0])


func choose(index: int) -> void:
	if not visible or index >= doors.size():
		return
	visible = false
	AudioManager.play_sfx(&"ui_click")
	chosen.emit(doors[index])


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	for k: int in doors.size():
		if event.is_action_pressed(StringName("choice_%d" % (k + 1))):
			get_viewport().set_input_as_handled()
			choose(k)
			return
