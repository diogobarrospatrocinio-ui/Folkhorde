class_name SafeArea
extends RefCounted
## The part of the screen of a phone that the camera and the round corners leave free. In the
## browser the page itself already stays out of them.


## Space to leave free at the left, top, right and bottom, in canvas pixels.
static func margins(view: Vector2) -> Vector4:
	if not OS.has_feature("mobile"):
		return Vector4.ZERO
	return of(Vector2(DisplayServer.window_get_size()), Rect2(DisplayServer.get_display_safe_area()), view)


static func of(window: Vector2, safe: Rect2, view: Vector2) -> Vector4:
	if window.x <= 0.0 or window.y <= 0.0 or not safe.has_area():
		return Vector4.ZERO
	var k: Vector2 = view / window
	return Vector4(maxf(safe.position.x, 0.0) * k.x, maxf(safe.position.y, 0.0) * k.y,
		maxf(window.x - safe.end.x, 0.0) * k.x, maxf(window.y - safe.end.y, 0.0) * k.y)
