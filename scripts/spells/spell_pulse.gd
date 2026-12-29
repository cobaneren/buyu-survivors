class_name SpellPulse
extends Node2D

## Havuzlu alan efekti halkası: Patla (explode) ve Çek (pull) dönüştürücülerini görselleştirir.

var _pool: NodePool
var _active: bool = false
var _elapsed: float = 0.0
var _duration: float = 0.32
var _radius: float = 90.0
var _color: Color = Color(1.0, 0.55, 0.25, 0.85)
var _inward: bool = false


func trigger(pool: NodePool, pos: Vector2, radius: float, color: Color, inward: bool = false, duration: float = 0.32) -> void:
	_pool = pool
	global_position = pos
	_radius = radius
	_color = color
	_inward = inward
	_duration = maxf(0.08, duration)
	_elapsed = 0.0
	_active = true
	queue_redraw()


func activate_from_pool() -> void:
	_active = false
	_elapsed = 0.0


func reset_for_pool() -> void:
	_active = false
	_elapsed = 0.0


func _process(delta: float) -> void:
	if not _active:
		return
	_elapsed += delta
	if _elapsed >= _duration:
		_active = false
		if _pool != null:
			_pool.release.call_deferred(self)
		return
	queue_redraw()


func _draw() -> void:
	if not _active:
		return
	var t: float = clampf(_elapsed / _duration, 0.0, 1.0)
	var current_radius: float = lerpf(_radius, 12.0, t) if _inward else lerpf(12.0, _radius, t)
	var alpha: float = (1.0 - t) * _color.a
	draw_circle(Vector2.ZERO, current_radius, Color(_color.r, _color.g, _color.b, alpha * 0.22))
	draw_arc(Vector2.ZERO, current_radius, 0.0, TAU, 32, Color(_color.r, _color.g, _color.b, alpha), 3.0)
