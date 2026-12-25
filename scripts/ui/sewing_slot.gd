class_name SewingSlot
extends Button
## One term of the sum of the Mesa de Costura: a toy with what the crew has and what it costs, the
## Remendado they make (a silhouette while it was never made), or an empty place.

const SILHOUETTE: Color = Color(0.09, 0.06, 0.17)
## The number, and the word of its unit in small letters.
const UNIT_LINE: String = "%s [font_size=24]%s[/font_size]"

var icon_side: float = 118.0
var _name: Label
var _count: RichTextLabel
var _picture: TextureRect
var _patch: PartPatch
var _mark: Label


static func make(id: String, box: Vector2, side: float) -> SewingSlot:
	var out: SewingSlot = SewingSlot.new()
	out.name = id
	out.icon_side = side
	out.custom_minimum_size = box
	out.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	UiStyle.follow_focus(out)
	out._build(box)
	return out


func _build(box: Vector2) -> void:
	var column: VBoxContainer = UiStyle.column(6)
	column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 12)
	add_child(column)
	_picture = Fabric.image(null, icon_side)
	column.add_child(_picture)
	_name = UiStyle.label("", 27, Fabric.CREAM)
	_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_name.custom_minimum_size = Vector2(box.x - 44.0, 0.0)
	_name.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_name.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_name.add_theme_constant_override(&"line_spacing", -4)
	column.add_child(_name)
	_count = UiStyle.rich(32)
	_count.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(_count)
	_mark = UiStyle.label("?", 96, SewingTable.GOLD)
	_mark.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_mark.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_mark.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_mark)


func show_empty() -> void:
	_picture.visible = false
	_name.visible = false
	_count.visible = false
	_mark.visible = true
	_clear_patch()
	Fabric.card_button(self, UiStyle.EDGE, Fabric.FELT.darkened(0.35))


## [param have] < 0 = nothing to pay with it.
func show_thing(image: Texture2D, title: String, have: int, need: int, unit_word: String) -> void:
	_show(image, title)
	var enough: bool = have >= need
	_count.visible = have >= 0
	_count.add_theme_font_size_override(&"normal_font_size", 32 if have < 10 else 27)
	_count.text = UNIT_LINE % [StatText.paint("%d/%d" % [have, need], UiStyle.MOSS if enough else UiStyle.RED), StatText.paint(unit_word, UiStyle.MUTED)]
	Fabric.card_button(self, UiStyle.MOSS if enough or have < 0 else UiStyle.RED, Fabric.FELT_LIGHT)


## What the sum makes. [param piece] = sewn on its corner.
func show_result(image: Texture2D, title: String, open: bool, piece: Texture2D = null) -> void:
	_show(image, title)
	_picture.modulate = Color.WHITE if open else SILHOUETTE
	_mark.visible = not open
	_name.visible = open
	_count.visible = false
	if piece != null:
		_patch = PartPatch.make(piece, 76.0)
		_patch.position = Vector2(custom_minimum_size.x - 92.0, 16.0)
		add_child(_patch)
	Fabric.card_button(self, SewingTable.GOLD, Fabric.FELT_LIGHT)


func _show(image: Texture2D, title: String) -> void:
	_clear_patch()
	_picture.visible = true
	_picture.texture = image
	_picture.modulate = Color.WHITE
	_mark.visible = false
	_name.visible = true
	# One long word gets smaller; more words may take a second line.
	var width: float = custom_minimum_size.x - 44.0
	var largest: int = 27
	for word: String in title.split(" "):
		largest = mini(largest, Fabric.font_size_for(word, 27, width - 6.0))
	Fabric.fill_label(_name, title, largest, 22, Vector2(width, 72.0))


func _clear_patch() -> void:
	if _patch != null:
		_patch.queue_free()
		_patch = null
