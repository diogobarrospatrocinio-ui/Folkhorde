class_name ReplayClip
extends RefCounted
## The best moment of a run, packed (ReplayFormat): frames of the same length, one after the
## other, plus what the player needs to rebuild the scene.

var bytes: PackedByteArray = PackedByteArray()
var stride: int = 0
var frames: int = 0
## Frame with the most conversions.
var peak_frame: int = 0
## Conversions in the window of the peak.
var conversions: int = 0
## The biggest Onda de Purificação inside the clip (0 = none).
var purification: int = 0
## Middle of those conversions.
var center: Vector3 = Vector3.ZERO
var wave: int = 1
var frame_seconds: float = 0.1


## The "+73!" of the replay: the Onda de Purificação, like in the game and on the card, or
## all the conversions of the peak if there was no wave.
func shown_count() -> int:
	return purification if purification > 0 else conversions


func seconds() -> float:
	return float(maxi(frames - 1, 0)) * frame_seconds


func peak_time() -> float:
	return float(peak_frame) * frame_seconds


func memory_bytes() -> int:
	return bytes.size()


func units_in(frame: int) -> int:
	return bytes.decode_u16(frame * stride + 12)


func conversions_in(frame: int) -> int:
	return bytes.decode_u16(frame * stride + 14)
