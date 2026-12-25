class_name CrewPatch
extends HudPiece
## The denim patch: the most common toy, the allies and their limit. The holey sock has no crew:
## scissors and what the toys she set free give to her weapons.

const TURN: float = -0.026
const ICON: Vector2 = Vector2(50.0, 42.0)

var icon: Texture2D
var first: String = ""
var second: String = ""
## The two texts one over the other (the holey sock).
var stacked: bool = false


func _init() -> void:
	super()
	size = Fabric.CREW.get_size() * Fabric.SCALE


func show_crew(count: int, limit: int, toy: Texture2D) -> void:
	_show(toy, str(count), "/%d" % limit, false)


func show_freed(caption: String, bonus: String) -> void:
	_show(Fabric.SCISSORS, bonus, caption, true)


func _show(picture: Texture2D, a: String, b: String, two_lines: bool) -> void:
	if picture == icon and a == first and b == second and two_lines == stacked:
		return
	icon = picture
	first = a
	second = b
	stacked = two_lines
	queue_redraw()


func _draw() -> void:
	draw_set_transform(size * 0.5, TURN)
	draw_texture_rect(Fabric.CREW, Rect2(-size * 0.5, size), false)
	var at: Vector2 = ICON - size * 0.5
	if icon != null:
		Fabric.stamp(self, icon, at)
	if stacked:
		Fabric.write(self, second, at + Vector2(36.0, -15.0), Fabric.font_size_for(second, 23, 108.0), Fabric.ICE)
		Fabric.write(self, first, at + Vector2(36.0, 12.0), Fabric.font_size_for(first, 35, 108.0), Fabric.CREAM)
	else:
		Fabric.write_share(self, first, second, at + Vector2(36.0, 0.0), 41, Fabric.ICE, 110.0)


## The words on the patch (tests).
func text() -> String:
	return "%s %s" % [second, first] if stacked else first + second
