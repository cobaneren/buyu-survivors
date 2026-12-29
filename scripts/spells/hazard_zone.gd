class_name HazardZone
extends Node2D

## Havuzlu kalıcı büyü alanı:
## - lava: yakan göl (sürekli hasar)
## - vortex: kaynar girdap (içine çeker + hasar)
## - sand: kum fırtınası (uzun süreli alan hasarı + hafif yavaşlatma)
## - vine: sarmaşık (kök salar + sıkarak hasar)

var _pool: NodePool
var _enemy_pool: NodePool
var _kind: String = "lava"
var _radius: float = 90.0
var _dps: int = 8
var _duration: float = 2.6
var _elapsed: float = 0.0
var _tick_timer: float = 0.0
var _color: Color = Color(0.98, 0.30, 0.12)
var _accent: Color = Color(1.0, 0.72, 0.22)
var _active: bool = false


func activate(
	pool: NodePool,
	enemy_pool: NodePool,
	pos: Vector2,
	kind: String,
	radius: float,
	tick_damage: int,
	duration: float,
	color: Color,
	accent: Color
) -> void:
	_pool = pool
	_enemy_pool = enemy_pool
	global_position = pos
	_kind = kind
	_radius = radius
	_dps = maxi(2, tick_damage)
	_duration = maxf(0.6, duration)
	_color = color
	_accent = accent
	_elapsed = 0.0
	_tick_timer = 0.08
	_active = true
	queue_redraw()


func activate_from_pool() -> void:
	_active = false
	_elapsed = 0.0


func reset_for_pool() -> void:
	_active = false
	_elapsed = 0.0
	_tick_timer = 0.0


func _process(delta: float) -> void:
	if not _active:
		return
	_elapsed += delta
	if _elapsed >= _duration:
		_active = false
		if _pool != null:
			_pool.release.call_deferred(self)
		return

	if _kind == "vortex" and _enemy_pool != null:
		_apply_vortex_pull(delta)

	_tick_timer -= delta
	if _tick_timer <= 0.0:
		_tick_timer = 0.35
		_apply_tick()

	queue_redraw()


func _apply_vortex_pull(delta: float) -> void:
	var r_sq: float = _radius * _radius
	for node: Node in _enemy_pool.get_active_nodes():
		var enemy: Enemy = node as Enemy
		if enemy == null or not enemy.is_alive():
			continue
		var d_sq: float = global_position.distance_squared_to(enemy.global_position)
		if d_sq <= r_sq and d_sq > 144.0:
			var to_center: Vector2 = (global_position - enemy.global_position).normalized()
			enemy.global_position += to_center * 105.0 * delta


func _apply_tick() -> void:
	if _enemy_pool == null:
		return
	var r_sq: float = _radius * _radius
	for node: Node in _enemy_pool.get_active_nodes():
		var enemy: Enemy = node as Enemy
		if enemy == null or not enemy.is_alive():
			continue
		if global_position.distance_squared_to(enemy.global_position) <= r_sq:
			enemy.take_damage(_dps)
			if not enemy.is_alive():
				continue
			match _kind:
				"vine":
					enemy.apply_root(0.55)
				"sand":
					enemy.apply_slow(0.38, 0.55)
				"lava":
					enemy.apply_slow(0.18, 0.45)


func _draw() -> void:
	if not _active:
		return
	var t: float = clampf(_elapsed / _duration, 0.0, 1.0)
	var fade: float = clampf((1.0 - t) * 2.2, 0.0, 1.0)
	var pulse: float = 0.92 + sin(_elapsed * 7.0) * 0.06
	var r: float = _radius * pulse

	draw_circle(Vector2.ZERO, r, Color(_color.r, _color.g, _color.b, 0.24 * fade))
	draw_arc(Vector2.ZERO, r, 0.0, TAU, 32, Color(_accent.r, _accent.g, _accent.b, 0.55 * fade), 2.5)

	if _kind == "vortex":
		var a: float = _elapsed * 5.0
		draw_arc(Vector2.ZERO, r * 0.65, a, a + 2.4, 20, Color(_accent.r, _accent.g, _accent.b, 0.72 * fade), 2.5)
		draw_arc(Vector2.ZERO, r * 0.35, -a, -a + 2.4, 16, Color(_accent.r, _accent.g, _accent.b, 0.72 * fade), 2.0)
	elif _kind == "vine":
		for i: int in range(6):
			var ang: float = float(i) * (TAU / 6.0) + 0.3
			draw_line(Vector2.ZERO, Vector2.from_angle(ang) * r * 0.9, Color(_accent.r, _accent.g, _accent.b, 0.55 * fade), 2.5)
	elif _kind == "sand":
		var swirl: float = _elapsed * 3.0
		draw_arc(Vector2.ZERO, r * 0.75, swirl, swirl + 1.8, 18, Color(_accent.r, _accent.g, _accent.b, 0.5 * fade), 2.0)
