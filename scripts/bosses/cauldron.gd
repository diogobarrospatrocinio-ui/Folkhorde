class_name Cauldron
extends Node3D
## One jack-in-the-box of the Marionetista ("cauldron" in the code and the data): only looks
## (CucaBoss owns its hp and its spell). Lit, the jester is out and bounces on its spring;
## broken, the box lies empty on its side.

const POT_MESH: Mesh = preload("res://assets/models/bosses/cauldron_pot.res")
const BREW_MESH: Mesh = preload("res://assets/models/bosses/cauldron_brew.res")
const MATERIAL: ShaderMaterial = preload("res://assets/models/bosses/cauldron_material.tres")
const LIT_OUTLINE: Color = Color(0.75, 0.25, 0.9)
const BROKEN_OUTLINE: Color = Color(0.05, 0.04, 0.07)
const HIT_FLASH_SECONDS: float = 0.12
## Rest between two flashes, so that a cauldron under attack does not stay white.
const HIT_FLASH_REST_SECONDS: float = 0.35
const SPELL_COLOR: Color = Color(0.85, 0.3, 1.0)
const PULSE_SECONDS: float = 0.45

var lit: bool = false

var _look: ModelLook
var _pot: Node3D
var _brew: MeshInstance3D
var _flash: float = -HIT_FLASH_REST_SECONDS
var _time: float = 0.0
var _radius: float = 1.0
## 0..1: how close the next re-corruption is (the pot swells and glows).
var _charge: float = 0.0
var _pulse: float = 0.0


func build(radius: float) -> void:
	_radius = radius
	_look = ModelLook.new(MATERIAL)
	_pot = Node3D.new()
	_pot.scale = Vector3.ONE * radius
	add_child(_pot)
	add_child(GroundShadow.make(Vector2.ONE * radius * 3.0))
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
	_charge = 0.0
	_pulse = 0.0
	_look.set_outline_color(LIT_OUTLINE if lit else BROKEN_OUTLINE)


## The spell is about to go off: 0 = quiet, 1 = now.
func set_charge(amount: float) -> void:
	_charge = clampf(amount, 0.0, 1.0)


## The spell goes off: the pot jumps and shines.
func pulse() -> void:
	_charge = 0.0
	_pulse = PULSE_SECONDS


func is_pulsing() -> bool:
	return _pulse > 0.0


func hit() -> void:
	if _flash <= -HIT_FLASH_REST_SECONDS:
		_flash = HIT_FLASH_SECONDS


func _process(delta: float) -> void:
	_time += delta
	if _flash > -HIT_FLASH_REST_SECONDS:
		_flash -= delta
		_look.set_flash(maxf(_flash, 0.0) / HIT_FLASH_SECONDS * 0.7)
	_pulse = maxf(_pulse - delta, 0.0)
	var kick: float = _pulse / PULSE_SECONDS
	if lit:
		# Quiet: it nods. Charging: it shakes and stretches. The pulse: a jump and a flash.
		var shake: float = _charge * 0.05 * sin(_time * 46.0)
		_pot.scale = Vector3(1.0 + shake + 0.35 * kick, 1.0 + 0.16 * _charge - shake + 0.5 * kick * kick, 1.0 + shake + 0.35 * kick) * _radius
		_brew.scale = Vector3(1.0, 1.0 + 0.04 * sin(_time * 7.0) + 0.5 * _charge + kick, 1.0)
		_look.set_aura(SPELL_COLOR, 0.55 * _charge + 1.2 * kick)
	else:
		_pot.scale = Vector3.ONE * _radius
		_look.set_aura(SPELL_COLOR, 0.0)
