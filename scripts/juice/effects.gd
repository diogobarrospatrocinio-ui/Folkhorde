class_name Effects
extends Node3D
## Every Etapa 5 effect node in one scene (scenes/main/effects.tscn), shared by the game
## and the benchmark: the Onda de Purificação (ConversionSystem), the time scale, juice
## wiring, pooled particles, damage numbers, elite hp bars and the full-screen overlay.

@onready var conversion: ConversionSystem = $ConversionSystem
@onready var time_scale: TimeScaleController = $TimeScale
@onready var juice: JuiceSystem = $Juice
@onready var particles: ParticlePool = $Particles
@onready var damage_numbers: DamageNumbers = $DamageNumbers
@onready var elite_bars: EliteBars = $EliteBars
@onready var overlay: JuiceOverlay = $Overlay
@onready var light: LightBurst = $LightBurst
@onready var strikes: Strikes = $Strikes
@onready var bits: SockBits = $SockBits
@onready var words: PowerWords = $PowerWords


func setup(crowd: CrowdManager, camera: FollowCamera, guardian: Guardian = null) -> void:
	bits.guardian = guardian
	words.guardian = guardian
	conversion.setup(crowd)
	elite_bars.setup(crowd)
	juice.numbers = damage_numbers
	juice.setup(crowd, camera, time_scale, overlay, particles, light, strikes)
