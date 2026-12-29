class_name SkyBlast
extends Node2D

## Ateş elementi için gökten düşen alev patlaması / meteor (havuzlu).
## Kısa bir uyarı çemberi sonrası büyük alan hasarı, sarsıntı ve ses efekti verir.

var _pool: NodePool
var _enemy_pool: NodePool
var _pulse_pool: NodePool
var _sfx: SoundFX
var _player: Player
var _active: bool = false
var _elapsed: float = 0.0
var _telegraph_time: float = 0.38
var _radius: float = 85.0
var _damage: int = 18
var _color: Color = Color(1.0, 0.42, 0.18)


func drop_at(
	pool: NodePool,
	enemy_pool: NodePool,
	pulse_pool: NodePool,
	sfx: SoundFX,
	player: Player,
	target_pos: Vector2,
	radius: float,
	damage: int,
	telegraph_time: float = 0.36
) -> void:
	_pool = pool
	_enemy_pool = enemy_pool
	_pulse_pool = pulse_pool
	_sfx = sfx
	_player = player
	global_position = target_pos
	_radius = radius
	_damage = maxi(6, damage)
	_telegraph_time = maxf(0.18, telegraph_time)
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
	if _elapsed >= _telegraph_time:
		_detonate()
		return
	queue_redraw()


func _detonate() -> void:
	_active = false
	if _pulse_pool != null:
		var pulse: SpellPulse = _pulse_pool.acquire() as SpellPulse
		if pulse != null:
			pulse.trigger(_pulse_pool, global_position, _radius, Color(1.0, 0.46, 0.16, 0.95), false, 0.36)
	if _sfx != null:
		_sfx.play("explosion", 0.12)
	if _player != null:
		_player.add_screen_shake(4.5)

	if _enemy_pool != null:
		var r_sq: float = _radius * _radius
		for node: Node in _enemy_pool.get_active_nodes():
			var enemy: Enemy = node as Enemy
			if enemy == null or not enemy.is_alive():
				continue
			if global_position.distance_squared_to(enemy.global_position) <= r_sq:
				enemy.take_damage(_damage)
				if enemy.is_alive():
					var away: Vector2 = (enemy.global_position - global_position).normalized()
					enemy.apply_knockback(away * 28.0)

	if _pool != null:
		_pool.release.call_deferred(self)


func _draw() -> void:
	if not _active:
		return
	var t: float = clampf(_elapsed / _telegraph_time, 0.0, 1.0)
	draw_circle(Vector2.ZERO, _radius, Color(_color.r, _color.g, _color.b, 0.12 + 0.18 * t))
	draw_arc(Vector2.ZERO, _radius, 0.0, TAU, 32, Color(1.0, 0.65, 0.25, 0.65), 2.5)
	# Gökten düşen ateş çekirdeği
	var inner_r: float = lerpf(8.0, _radius, t)
	draw_arc(Vector2.ZERO, inner_r, 0.0, TAU, 24, Color(1.0, 0.90, 0.45, 0.85), 2.0)
	var drop_y: float = lerpf(-180.0, 0.0, t * t)
	draw_circle(Vector2(0, drop_y), 14.0 + 6.0 * t, Color(1.0, 0.45, 0.16, 0.95))
	draw_circle(Vector2(0, drop_y), 7.0 + 3.0 * t, Color(1.0, 0.92, 0.55, 0.95))
