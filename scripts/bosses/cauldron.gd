class_name Cauldron
extends Node3D
## One cauldron of the Cuca: only looks (CucaBoss owns its hp and its spell). Lit it glows
## purple and boils; broken it lies dark on the ground.

const POT_COLOR: Color = Color(0.12, 0.1, 0.14)
const LIT_COLOR: Color = Color(0.75, 0.2, 1.0)
const HIT_FLASH_SECONDS: float = 0.12

var lit: bool = false

var _pot_material: StandardMaterial3D
var _brew_material: StandardMaterial3D
var _pot: Node3D
var _brew: MeshInstance3D
var _flash: float = 0.0
var _time: float = 0.0


func build(radius: float) -> void:
	_pot_material = StandardMaterial3D.new()
	_pot_material.albedo_color = POT_COLOR
	_pot_material.roughness = 0.7
	_pot_material.emission_enabled = true
	_pot_material.emission = Color.BLACK
	_brew_material = StandardMaterial3D.new()
	_brew_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_brew_material.albedo_color = LIT_COLOR
	_pot = Node3D.new()
	add_child(_pot)
	var belly: SphereMesh = SphereMesh.new()
	belly.radius = radius
	belly.height = radius * 1.7
	belly.radial_segments = 16
	belly.rings = 8
	belly.material = _pot_material
	_add(belly, Vector3(0.0, radius * 0.85, 0.0))
	var rim: CylinderMesh = CylinderMesh.new()
	rim.top_radius = radius * 0.92
	rim.bottom_radius = radius * 0.82
	rim.height = radius * 0.3
	rim.radial_segments = 16
	rim.rings = 1
	rim.material = _pot_material
	_add(rim, Vector3(0.0, radius * 1.6, 0.0))
	var brew: CylinderMesh = CylinderMesh.new()
	brew.top_radius = radius * 0.78
	brew.bottom_radius = radius * 0.78
	brew.height = 0.06
	brew.radial_segments = 16
	brew.rings = 1
	brew.material = _brew_material
	_brew = _add(brew, Vector3(0.0, radius * 1.76, 0.0))
	set_lit(true)


func set_lit(value: bool) -> void:
	lit = value
	_brew.visible = lit
	_pot.rotation.z = 0.0 if lit else 1.35
	_pot.position.y = 0.0


func hit() -> void:
	_flash = HIT_FLASH_SECONDS


func _process(delta: float) -> void:
	_time += delta
	_flash = maxf(_flash - delta, 0.0)
	_pot_material.emission = Color(0.7, 0.7, 0.7) * (_flash / HIT_FLASH_SECONDS)
	if lit:
		_brew.scale = Vector3.ONE * (1.0 + 0.06 * sin(_time * 7.0))


func _add(mesh: Mesh, at: Vector3) -> MeshInstance3D:
	var instance: MeshInstance3D = MeshInstance3D.new()
	instance.mesh = mesh
	instance.position = at
	instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_pot.add_child(instance)
	return instance
