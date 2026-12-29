class_name LightningBolt
extends Node2D

## Havuzlu anlık şimşek çizgisi (Elektrik karışımı için gerçek zincir yıldırım görseli).

var _pool: NodePool
var _active: bool = false
var _elapsed: float = 0.0
var _duration: float = 0.16
var _points: PackedVector2Array = PackedVector2Array()
var _color: Color = Color(1.0, 0.92, 0.28)


func strike(pool: NodePool, from_pos: Vector2, to_pos: Vector2, color: Color = Color(1.0, 0.92, 0.28)) -> void:
	_pool = pool
	global_position = from_pos
	_color = color
	_elapsed = 0.0
	_duration = 0.16
	_points.clear()

	var rel: Vector2 = to_pos - from_pos
	var dist: float = rel.length()
	var steps: int = clampi(int(dist / 34.0), 3, 8)
	var perp: Vector2 = Vector2(-rel.y, rel.x).normalized() if dist > 0.1 else Vector2.UP

	_points.append(Vector2.ZERO)
	for i: int in range(1, steps):
		var frac: float = float(i) / float(steps)
		var jitter: float = randf_range(-16.0, 16.0)
		_points.append(rel * frac + perp * jitter)
	_points.append(rel)

	_active = true
	queue_redraw()


func activate_from_pool() -> void:
	_active = false
	_elapsed = 0.0


func reset_for_pool() -> void:
	_active = false
	_elapsed = 0.0
	_points.clear()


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
	if not _active or _points.size() < 2:
		return
	var alpha: float = clampf(1.0 - (_elapsed / _duration), 0.0, 1.0)
	draw_polyline(_points, Color(_color.r, _color.g, _color.b, alpha * 0.55), 7.0)
	draw_polyline(_points, Color(1.0, 1.0, 0.92, alpha), 2.5)
