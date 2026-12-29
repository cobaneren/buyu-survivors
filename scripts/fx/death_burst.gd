class_name DeathBurst
extends Node2D

## Havuzlu ölüm/darbe parçacık patlaması (tek düğümde 6-8 hafif şekil çizer).

var _pool: NodePool
var _active: bool = false
var _elapsed: float = 0.0
var _duration: float = 0.36
var _color: Color = Color(1.0, 0.4, 0.4)
var _dirs: Array[Vector2] = []
var _speeds: Array[float] = []
var _sizes: Array[float] = []


func spawn_burst(pool: NodePool, pos: Vector2, color: Color, count: int = 7, power: float = 1.0) -> void:
	_pool = pool
	global_position = pos
	_color = color
	_elapsed = 0.0
	_duration = 0.34 * power
	_dirs.clear()
	_speeds.clear()
	_sizes.clear()
	for i: int in range(count):
		var ang: float = (float(i) / float(maxi(1, count))) * TAU + randf_range(-0.3, 0.3)
		_dirs.append(Vector2.from_angle(ang))
		_speeds.append(randf_range(95.0, 210.0) * power)
		_sizes.append(randf_range(3.5, 6.5) * power)
	_active = true
	queue_redraw()


func activate_from_pool() -> void:
	_active = false
	_elapsed = 0.0


func reset_for_pool() -> void:
	_active = false
	_elapsed = 0.0
	_dirs.clear()
	_speeds.clear()
	_sizes.clear()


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
	var ease_out: float = 1.0 - (1.0 - t) * (1.0 - t)
	var alpha: float = 1.0 - t
	var col: Color = Color(_color.r, _color.g, _color.b, alpha)
	for i: int in range(_dirs.size()):
		var p: Vector2 = _dirs[i] * (_speeds[i] * ease_out * _duration)
		var r: float = maxf(1.0, _sizes[i] * (1.0 - t * 0.7))
		draw_circle(p, r, col)
