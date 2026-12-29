class_name DamageNumber
extends Node2D

## Havuzlu uçan hasar sayısı.

var _pool: NodePool
var _active: bool = false
var _elapsed: float = 0.0
var _duration: float = 0.55
var _velocity: Vector2 = Vector2.ZERO
var _text: String = "0"
var _color: Color = Color.WHITE
var _font_size: int = 20


func show_number(pool: NodePool, pos: Vector2, amount: int, color: Color = Color.WHITE, big: bool = false) -> void:
	_pool = pool
	global_position = pos + Vector2(randf_range(-10.0, 10.0), randf_range(-18.0, -8.0))
	_text = str(amount)
	_color = color
	_font_size = 26 if big else 18
	_velocity = Vector2(randf_range(-28.0, 28.0), randf_range(-95.0, -68.0))
	_elapsed = 0.0
	_duration = 0.62 if big else 0.48
	_active = true
	scale = Vector2.ONE * (1.28 if big else 1.0)
	queue_redraw()


func activate_from_pool() -> void:
	_active = false
	_elapsed = 0.0


func reset_for_pool() -> void:
	_active = false
	_elapsed = 0.0
	scale = Vector2.ONE


func _process(delta: float) -> void:
	if not _active:
		return
	_elapsed += delta
	if _elapsed >= _duration:
		_active = false
		if _pool != null:
			_pool.release.call_deferred(self)
		return
	global_position += _velocity * delta
	_velocity.y += 180.0 * delta
	scale = scale.lerp(Vector2.ONE, minf(1.0, delta * 10.0))
	queue_redraw()


func _draw() -> void:
	if not _active:
		return
	var font: Font = ThemeDB.fallback_font
	if font == null:
		return
	var t: float = clampf(_elapsed / _duration, 0.0, 1.0)
	var alpha: float = clampf((1.0 - t) * 1.6, 0.0, 1.0)
	var outline_col: Color = Color(0.0, 0.0, 0.0, alpha * 0.85)
	var text_col: Color = Color(_color.r, _color.g, _color.b, alpha)
	draw_string_outline(font, Vector2(-16, 0), _text, HORIZONTAL_ALIGNMENT_CENTER, 32, _font_size, 4, outline_col)
	draw_string(font, Vector2(-16, 0), _text, HORIZONTAL_ALIGNMENT_CENTER, 32, _font_size, text_col)
