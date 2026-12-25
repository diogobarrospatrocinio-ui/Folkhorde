class_name HudPiece
extends Control
## One piece of the panel of the run. It is drawn again only when what it shows changes; its
## jumps move or scale the control, which draws nothing again.

const HOP_SECONDS: float = 0.24

var _hop: Tween


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


## A small jump. Off with the option of fewer effects.
func hop(strength: float = 0.16) -> void:
	if Settings.reduced_shake or not is_inside_tree():
		return
	if _hop != null and _hop.is_valid():
		_hop.kill()
	pivot_offset = size * 0.5
	scale = Vector2.ONE * (1.0 + strength)
	_hop = create_tween()
	_hop.tween_property(self, ^"scale", Vector2.ONE, HOP_SECONDS).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
