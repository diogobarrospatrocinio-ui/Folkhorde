class_name WeaponLookData
extends Resource
## How a weapon looks and moves in the world (WeaponRing): its toy, its three moments (it gets
## ready, it attacks, it comes back), what it throws and the mark of its blow. Looks only, with one
## exception: shot_speed is how long what it throws takes to arrive.

## The way it attacks. Two weapons that share one would look the same: evolutions do.
enum Act {
	SHOOT,  ## Flies away itself, straight (needle).
	LEAP,   ## Jumps on the enemy and closes (scissors).
	SWELL,  ## Swells and bursts (pincushion).
	TAPE,   ## Whips something long out and back (tape measure).
	SLING,  ## Stretches its rubber and lets go (slingshot).
	YOYO,   ## Goes from one enemy to the next on its string.
	LOOP,   ## A wide loop, spinning (hanger).
	BAG,    ## Shakes and drops what it carries (marbles).
	SHAKE,  ## Shakes hard (rattle).
	BEAT,   ## Two sticks beat it (drum).
	UNROLL, ## Its tongue unrolls (party horn).
	BOX,    ## Stays on the ground and opens (music box).
	SWING,  ## Goes around the sock (ruler).
	DRIP,   ## Leans over and drips (candle).
	TIP,    ## Turns over (pot of slime).
	SPRAY,  ## A jet for a while (water toy).
	RIDE,   ## Runs on the ground by itself (little train).
}

@export var mesh: Mesh
@export var act: Act = Act.SHOOT
@export_range(0.1, 5.0, 0.05) var size: float = 1.0
## Seconds it takes to get ready, inside its rest: the damage is never late.
@export_range(0.0, 2.0, 0.01, "suffix:s") var windup: float = 0.25
## It stands (pot, drum, candle) instead of pointing at the enemy.
@export var upright: bool = false

@export_group("Sewn on it")
## Where the golden patch of the level III goes, and the piece of toy of the holey sock.
@export var patch_at: Vector3 = Vector3(0.0, 0.0, 0.2)
@export_range(0.1, 3.0, 0.05) var patch_size: float = 0.9
@export var piece_at: Vector3 = Vector3(0.0, -0.4, 0.2)
@export_range(0.1, 3.0, 0.05) var piece_size: float = 1.0

@export_group("What it throws")
@export var shot: WeaponProps.Shape = WeaponProps.Shape.NONE
@export_range(0.1, 5.0, 0.05) var shot_size: float = 1.0
## One after the other (only the white parts of the thing take them).
@export var shot_colors: PackedColorArray = PackedColorArray([Color.WHITE])
@export_range(1.0, 80.0, 0.5, "suffix:m/s") var shot_speed: float = 28.0

@export_group("Mark of the blow")
@export var mark: HitMarks.Kind = HitMarks.Kind.NONE
@export var mark_color: Color = Color.WHITE
@export_range(0.05, 5.0, 0.05, "suffix:m") var mark_size: float = 0.6
@export_range(0.05, 1.0, 0.05, "suffix:s") var mark_seconds: float = 0.7
