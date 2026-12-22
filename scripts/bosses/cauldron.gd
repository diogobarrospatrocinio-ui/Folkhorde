class_name Cauldron
extends Node3D
## One cauldron of the Cuca: only looks (CucaBoss owns its hp and its spell). Lit it glows
## purple and boils; broken it lies dark on the ground.

const POT_MESH: Mesh = preload("res://assets/models/bosses/cauldron_pot.res")
const BREW_MESH: Mesh = preload("res://assets/models/bosses/cauldron_brew.res")
const MATERIAL: ShaderMaterial = preload("res://assets/models/bosses/cauldron_material.tres")
const LIT_OUTLINE: Color = Color(0.75, 0.25, 0.9)
const BROKEN_OUTLINE: Color = Color(0.05, 0.04, 0.07)
const HIT_FLASH_SECONDS: float = 0.12
## Rest between two flashes, so that a cauldron under attack does not stay white.
const HIT_FLASH_REST_SECONDS: float = 0.35

var lit: bool = false

var _look: ModelLook
var _pot: Node3D
var _brew: MeshInstance3D
var _flash: float = -HIT_FLASH_REST_SECONDS
var _time: float = 0.0


func build(radius: float) -> void:
	_look = ModelLook.new(MATERIAL)
	_pot = Node3D.new()
	_pot.scale = Vector3.ONE * radius
	add_child(_pot)
	var iron: MeshInstance3D = MeshInstance3D.new()
	iron.mesh = POT_MESH
	_brew = MeshInstance3D.new()
	_brew.mesh = BREW_MESH
	_pot.add_child(iron)
	_pot.add_child(_brew)
	var nodes: Array[GeometryInstance3D] = [iron, _brew]
	_look.wear(nodes)
	set_lit(true)


func set_lit(value: bool) -> void:
	lit = value
	_brew.visible = lit
	_pot.rotation.z = 0.0 if lit else 1.35
	_look.set_outline_color(LIT_OUTLINE if lit else BROKEN_OUTLINE)


func hit() -> void:
	if _flash <= -HIT_FLASH_REST_SECONDS:
		_flash = HIT_FLASH_SECONDS


func _process(delta: float) -> void:
	_time += delta
	if _flash > -HIT_FLASH_REST_SECONDS:
		_flash -= delta
		_look.set_flash(maxf(_flash, 0.0) / HIT_FLASH_SECONDS * 0.7)
	if lit:
		_brew.scale = Vector3(1.0, 1.0 + 0.04 * sin(_time * 7.0), 1.0)
