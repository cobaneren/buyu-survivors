class_name FloatingJoystick
extends Control

## Single-hand dynamic floating joystick.
## Appears wherever the player presses on the screen and disappears on release.
## Supports Android touch and desktop mouse drag fallback.

@export var max_radius: float = 68.0
@export var deadzone: float = 8.0
@export var base_color: Color = Color(1.0, 1.0, 1.0, 0.22)
@export var rim_color: Color = Color(1.0, 1.0, 1.0, 0.55)
@export var knob_color: Color = Color(0.95, 0.9, 1.0, 0.85)
@export var allow_mouse_fallback: bool = true

var direction: Vector2 = Vector2.ZERO
var is_active: bool = false

var _touch_index: int = -1
var _using_mouse: bool = false
var _origin: Vector2 = Vector2.ZERO
var _knob_pos: Vector2 = Vector2.ZERO


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	process_mode = Node.PROCESS_MODE_PAUSABLE


func reset() -> void:
	is_active = false
	_touch_index = -1
	_using_mouse = false
	direction = Vector2.ZERO
	queue_redraw()


func _input(event: InputEvent) -> void:
	if get_tree().paused:
		if is_active:
			reset()
		return

	if event is InputEventScreenTouch:
		var touch := event as InputEventScreenTouch
		if touch.pressed and _touch_index == -1:
			_begin_drag(touch.position)
			_touch_index = touch.index
		elif not touch.pressed and touch.index == _touch_index:
			reset()
	elif event is InputEventScreenDrag:
		var drag := event as InputEventScreenDrag
		if drag.index == _touch_index and is_active:
			_update_drag(drag.position)
	elif allow_mouse_fallback and event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT:
			if mb.pressed and not is_active and _touch_index == -1:
				# Ignore clicks directly over interactive UI buttons.
				var hovered := get_viewport().gui_get_hovered_control()
				if hovered is BaseButton:
					return
				_begin_drag(mb.position)
				_using_mouse = true
			elif not mb.pressed and _using_mouse:
				reset()
	elif allow_mouse_fallback and event is InputEventMouseMotion and _using_mouse and is_active:
		_update_drag((event as InputEventMouseMotion).position)


func _begin_drag(pos: Vector2) -> void:
	is_active = true
	_origin = pos
	_knob_pos = pos
	direction = Vector2.ZERO
	queue_redraw()


func _update_drag(pos: Vector2) -> void:
	var delta := pos - _origin
	var dist := delta.length()
	if dist > max_radius:
		delta = delta.normalized() * max_radius
		dist = max_radius
	_knob_pos = _origin + delta
	if dist < deadzone:
		direction = Vector2.ZERO
	else:
		var scaled := (dist - deadzone) / maxf(1.0, max_radius - deadzone)
		direction = delta.normalized() * clampf(scaled, 0.0, 1.0)
	queue_redraw()


func _draw() -> void:
	if not is_active:
		return
	draw_circle(_origin, max_radius, base_color)
	draw_arc(_origin, max_radius, 0.0, TAU, 36, rim_color, 3.0, true)
	draw_circle(_knob_pos, max_radius * 0.42, knob_color)
	draw_arc(_knob_pos, max_radius * 0.42, 0.0, TAU, 24, Color(1.0, 1.0, 1.0, 0.95), 2.0, true)
