class_name DebtNote
extends Control
## The slip of the credit (Fiado): what the piggy bank will want at the end of the next wave.

const PAPER: Color = Color("ffe9c4")
const TURN: float = -0.03

var amount: int = 0


func _init() -> void:
	name = "Debt"
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = false


func show_debt(debt: ShopDebt) -> void:
	visible = debt != null
	amount = debt.amount if debt != null else 0
	queue_redraw()


func _draw() -> void:
	draw_set_transform(size * 0.5, TURN)
	var box: Rect2 = Rect2(-size * 0.5 + Vector2(4.0, 4.0), size - Vector2(8.0, 8.0))
	var paper: StyleBoxFlat = UiStyle.flat(PAPER, 8)
	paper.border_color = Fabric.INK
	paper.set_border_width_all(4)
	draw_style_box(paper, box)
	var font: Font = UiStyle.TEXT_FONT
	var words: String = tr(&"SHOP_DEBT")
	var letters: int = Fabric.font_size_for(words, 24, box.size.x - 16.0)
	draw_string(font, Vector2(box.position.x, -6.0), words, HORIZONTAL_ALIGNMENT_CENTER, box.size.x, letters, Fabric.INK)
	draw_string(font, Vector2(box.position.x, 26.0), "-%d" % amount, HORIZONTAL_ALIGNMENT_CENTER, box.size.x, 34, EffectLine.LOSS_DARK)
