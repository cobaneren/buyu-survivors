class_name PlatformHelper
extends RefCounted

## Android / PC platform tespiti, çentik güvenli alanı (safe area) ve tam ekran geçişi.


static func is_mobile() -> bool:
	return OS.has_feature("android") or OS.has_feature("mobile")


static func is_fullscreen() -> bool:
	var mode: DisplayServer.WindowMode = DisplayServer.window_get_mode()
	return mode == DisplayServer.WINDOW_MODE_FULLSCREEN or mode == DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN


static func toggle_fullscreen() -> void:
	if is_mobile():
		return
	if is_fullscreen():
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	else:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)


static func apply_safe_area(target: MarginContainer, base_padding: int = 16) -> void:
	if target == null:
		return

	var left_pad: int = base_padding
	var top_pad: int = base_padding
	var right_pad: int = base_padding
	var bottom_pad: int = base_padding

	if is_mobile():
		var safe_rect: Rect2i = DisplayServer.get_display_safe_area()
		var win_size: Vector2i = DisplayServer.window_get_size()
		var vp_size: Vector2 = target.get_viewport_rect().size

		if win_size.x > 0 and win_size.y > 0 and safe_rect.size.x > 0 and safe_rect.size.y > 0:
			var scale_x: float = vp_size.x / float(win_size.x)
			var scale_y: float = vp_size.y / float(win_size.y)

			left_pad = maxi(base_padding, int(round(safe_rect.position.x * scale_x)))
			top_pad = maxi(base_padding, int(round(safe_rect.position.y * scale_y)))
			right_pad = maxi(base_padding, int(round((win_size.x - safe_rect.end.x) * scale_x)))
			bottom_pad = maxi(base_padding, int(round((win_size.y - safe_rect.end.y) * scale_y)))

	target.add_theme_constant_override("margin_left", left_pad)
	target.add_theme_constant_override("margin_top", top_pad)
	target.add_theme_constant_override("margin_right", right_pad)
	target.add_theme_constant_override("margin_bottom", bottom_pad)
