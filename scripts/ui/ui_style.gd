class_name UiStyle
extends RefCounted
## Shared look of the placeholder UI (labels with outline, flat panels).


static func label(text: String, size: int, color: Color) -> Label:
	var l: Label = Label.new()
	l.text = text
	l.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	l.add_theme_font_size_override(&"font_size", size)
	l.add_theme_color_override(&"font_color", color)
	l.add_theme_color_override(&"font_outline_color", Color(0.0, 0.0, 0.0, 0.9))
	l.add_theme_constant_override(&"outline_size", maxi(int(size / 8.0), 3))
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


static func button(text: String, size: int, min_size: Vector2) -> Button:
	var b: Button = Button.new()
	b.text = text
	b.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	b.add_theme_font_size_override(&"font_size", size)
	b.custom_minimum_size = min_size
	b.focus_mode = Control.FOCUS_ALL
	return b


static func panel_style(border: Color) -> StyleBoxFlat:
	var box: StyleBoxFlat = StyleBoxFlat.new()
	box.bg_color = Color(0.08, 0.06, 0.12, 0.92)
	box.border_color = border
	box.set_border_width_all(4)
	box.set_corner_radius_all(10)
	box.set_content_margin_all(16)
	return box


static func dim() -> ColorRect:
	var rect: ColorRect = ColorRect.new()
	rect.color = Color(0.02, 0.0, 0.04, 0.72)
	rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	return rect
