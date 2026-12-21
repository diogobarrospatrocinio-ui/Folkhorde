class_name CameraConfig
extends Resource
## Dynamic zoom (design section 3): the camera pulls back as the Legion Force grows.

## Camera distance with a tiny horde.
@export_range(4.0, 80.0, 0.1, "suffix:m") var near_distance: float = 15.0
## Camera distance at force_for_far (and above).
@export_range(4.0, 80.0, 0.1, "suffix:m") var far_distance: float = 34.0
## Legion Force at which the camera reaches far_distance.
@export_range(1, 2000, 1) var force_for_far: int = 120
## x = Legion Force / force_for_far (0..1), y = 0 (near) .. 1 (far).
@export var zoom_curve: Curve
## Higher = the camera follows zoom changes faster. Keep it low so it never snaps.
@export_range(0.1, 20.0, 0.05) var zoom_sharpness: float = 1.2


## Target camera distance for a Legion Force.
func distance_for_force(force: int) -> float:
	var x: float = clampf(float(force) / float(maxi(force_for_far, 1)), 0.0, 1.0)
	var t: float = zoom_curve.sample_baked(x) if zoom_curve != null else x
	return lerpf(near_distance, far_distance, clampf(t, 0.0, 1.0))
