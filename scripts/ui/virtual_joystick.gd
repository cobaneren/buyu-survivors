class_name TouchJoystick
extends Control

## Yalnızca Android / dokunmatik cihazlarda görünen sanal joystick.
## PC'de otomatik gizlenir ve girdi üretmez.

@export var max_radius: float = 72.0
@export var deadzone: float = 0.14

var _touch_index: int = -1
var _base_center: Vector2 = Vector2.ZERO
var _knob_offset: Vector2 = Vector2.ZERO
var _direction: Vector2 = Vector2.ZERO


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	if not PlatformHelper.is_mobile():
		visible = false
		set_process_input(false)
		return

	visible = true
	resized.connect(_update_rest_center)
	_update_rest_center()


func get_direction() -> Vector2:
	return _direction


func reset_stick() -> void:
	_touch_index = -1
	_knob_offset = Vector2.ZERO
	_direction = Vector2.ZERO
	_update_rest_center()
	queue_redraw()


func _input(event: InputEvent) -> void:
	if not visible or get_tree().paused:
		return

	if event is InputEventScreenTouch:
		var touch: InputEventScreenTouch = event as InputEventScreenTouch
		var local_pos: Vector2 = get_global_transform_with_canvas().affine_inverse() * touch.position
		if touch.pressed:
			if _touch_index == -1 and Rect2(Vector2.ZERO, size).has_point(local_pos):
				_touch_index = touch.index
				_base_center = local_pos
				_update_knob(local_pos)
		elif touch.index == _touch_index:
			reset_stick()
	elif event is InputEventScreenDrag:
		var drag: InputEventScreenDrag = event as InputEventScreenDrag
		if drag.index == _touch_index:
			var local_pos: Vector2 = get_global_transform_with_canvas().affine_inverse() * drag.position
			_update_knob(local_pos)


func _update_knob(local_pos: Vector2) -> void:
	var delta: Vector2 = local_pos - _base_center
	var dist: float = delta.length()
	if dist > max_radius:
		delta = delta / dist * max_radius
	_knob_offset = delta

	var raw_dir: Vector2 = delta / max_radius
	if raw_dir.length() < deadzone:
		_direction = Vector2.ZERO
	else:
		_direction = raw_dir
	queue_redraw()


func _update_rest_center() -> void:
	_base_center = Vector2(maxf(max_radius + 32.0, size.x * 0.42), size.y - maxf(max_radius + 32.0, size.y * 0.36))
	queue_redraw()


func _draw() -> void:
	if not visible:
		return

	var base_alpha: float = 0.38 if _touch_index != -1 else 0.22
	draw_circle(_base_center, max_radius, Color(0.85, 0.92, 1.0, base_alpha))
	draw_arc(_base_center, max_radius, 0.0, TAU, 32, Color(0.65, 0.85, 1.0, 0.55), 3.0)
	draw_circle(_base_center + _knob_offset, max_radius * 0.40, Color(0.35, 0.80, 1.0, 0.72))
