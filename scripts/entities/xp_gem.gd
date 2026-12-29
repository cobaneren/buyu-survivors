class_name XpGem
extends Area2D

## Düşman ölünce düşen deneyim taşı (XP).
## NodePool üzerinden yönetilir; oyuncu yaklaşınca oyuncuya doğru çekilir.

@export var value: int = 15
@export var attract_speed: float = 420.0
@export var collect_distance: float = 28.0

var _pool: NodePool
var _player: Player
var _on_collected: Callable
var _active: bool = false
var _magnetized: bool = false
var _bob_time: float = 0.0


func spawn(pool: NodePool, player: Player, spawn_pos: Vector2, xp_value: int, on_collected: Callable) -> void:
	_pool = pool
	_player = player
	value = xp_value
	_on_collected = on_collected
	_active = true
	_magnetized = false
	_bob_time = randf() * TAU
	global_position = spawn_pos
	queue_redraw()


func activate_from_pool() -> void:
	_active = false
	_magnetized = false


func reset_for_pool() -> void:
	_active = false
	_magnetized = false


func _physics_process(delta: float) -> void:
	if not _active or _player == null:
		return

	_bob_time += delta * 4.5
	var to_player: Vector2 = _player.global_position - global_position
	var dist_sq: float = to_player.length_squared()
	var pickup_radius: float = _player.pickup_radius

	if dist_sq <= pickup_radius * pickup_radius:
		_magnetized = true

	if _magnetized:
		var dist: float = sqrt(maxf(dist_sq, 0.0001))
		if dist <= collect_distance:
			_collect()
			return
		var dir: Vector2 = to_player / dist
		global_position += dir * attract_speed * delta


func _collect() -> void:
	if not _active:
		return
	_active = false
	if _on_collected.is_valid():
		_on_collected.call(value)
	if _pool != null:
		_pool.release.call_deferred(self)


func _draw() -> void:
	var pts: PackedVector2Array = PackedVector2Array([
		Vector2(0, -9),
		Vector2(7, 0),
		Vector2(0, 9),
		Vector2(-7, 0)
	])
	draw_colored_polygon(pts, Color(0.28, 0.92, 0.65))
	draw_polyline(PackedVector2Array([pts[0], pts[1], pts[2], pts[3], pts[0]]), Color(0.80, 1.0, 0.90), 1.5)
