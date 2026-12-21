class_name ProjectileAttackData
extends Resource
## Ranged attack used by a unit while it is an ENEMY (Morcego, later Boitatá): it keeps
## its distance and shoots pooled projectiles at the Guardian. Allies in the way block
## them (design section 6.1). As an ally the unit fights in melee.

@export_range(0.5, 40.0, 0.5, "suffix:m") var shoot_range: float = 7.0
## The shooter stops approaching at this distance from the Guardian.
@export_range(0.5, 40.0, 0.5, "suffix:m") var keep_distance: float = 5.5
@export_range(0.1, 20.0, 0.05, "suffix:s") var interval: float = 1.8
@export_range(0.5, 60.0, 0.5, "suffix:m/s") var speed: float = 9.0
## Projectile damage = the unit's damage (with the wave bonus) times this.
@export_range(0.0, 10.0, 0.05) var damage_multiplier: float = 1.0
@export_range(0.05, 2.0, 0.05, "suffix:m") var hit_radius: float = 0.35
@export_range(0.1, 10.0, 0.1, "suffix:s") var lifetime: float = 2.0
