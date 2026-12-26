class_name SockBust
extends TextureRect
## The sock of the run with her finds (SockFinds), small, at the top of the shop. Drawn once each
## time a find comes or goes.

const PIXELS: Vector2i = Vector2i(220, 200)
## Share of her height in the picture, and its middle: head and leg, without the cuff.
const TALL: float = 0.92
const MIDDLE: Vector2 = Vector2(0.0, 0.56)

var portrait: ModelPortrait
var _worn: Array[RelicData] = []
var _guardian: GuardianData


func _init() -> void:
	name = "Sock"
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR


func show_sock(guardian: GuardianData, relics: Array[RelicData]) -> void:
	if guardian == null or guardian.mesh == null:
		visible = false
		return
	var worn: Array[RelicData] = SockFinds.in_sight(relics)
	if portrait != null and guardian == _guardian and worn == _worn:
		return
	_guardian = guardian
	_worn = worn
	if portrait == null:
		portrait = ModelPortrait.create(guardian.mesh, guardian.material, PIXELS, guardian.rig)
		add_child(portrait)
		texture = portrait.get_texture()
		portrait.look_closer(TALL, MIDDLE)
	portrait.change_mesh(SockFinds.dress(guardian, relics))
