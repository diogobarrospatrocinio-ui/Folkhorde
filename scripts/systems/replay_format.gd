class_name ReplayFormat
extends RefCounted
## How a frame of the replay is packed (best moment of the run). Everything is quantised:
## places to 2 mm, heights to 3 cm, directions to 1.4 degrees, sizes to 5%.
##
## Header (HEADER_BYTES): time f32 | guardian x, z u16 | guardian facing u8 | boss kind u8
## (0 = none) | boss x, z u16 | boss facing u8 | aura radius u8 | units u16.
## Unit (UNIT_BYTES): index in the crowd u16 | x, z u16 | height u8 | type (3 bits), level - 1
## (2 bits), enemy, elite, hunter | facing u8 | size u8.

const HEADER_BYTES: int = 18
const UNIT_BYTES: int = 10
## Half of the span of the places, in metres.
const HALF_SPAN: float = 40.0
const PLACE_SCALE: float = 65535.0 / (HALF_SPAN * 2.0)
const HEIGHT_SCALE: float = 32.0
const SIZE_SCALE: float = 20.0
const AURA_SCALE: float = 10.0
const TYPE_MASK: int = 7
const ENEMY_BIT: int = 32
const ELITE_BIT: int = 64
const HUNTER_BIT: int = 128


static func pack_place(value: float) -> int:
	return clampi(roundi((value + HALF_SPAN) * PLACE_SCALE), 0, 65535)


static func place(packed: int) -> float:
	return float(packed) / PLACE_SCALE - HALF_SPAN


static func pack_height(value: float) -> int:
	return clampi(roundi(value * HEIGHT_SCALE), 0, 255)


static func pack_size(value: float) -> int:
	return clampi(roundi(value * SIZE_SCALE), 0, 255)


static func pack_facing(direction: Vector2) -> int:
	return posmod(roundi(direction.angle() / TAU * 256.0), 256)


static func facing(packed: int) -> Vector2:
	return Vector2.from_angle(float(packed) / 256.0 * TAU)


static func level_of(kind: int) -> int:
	return ((kind >> 3) & 3) + 1
