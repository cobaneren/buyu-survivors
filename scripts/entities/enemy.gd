class_name Enemy
extends Area2D

## Tek tip temel düşman: oyuncuyu takip eder, temas halinde hasar verir.
## NodePool üzerinden yönetilir (instantiate/queue_free yerine sıfırlanıp tekrar kullanılır).

@export var move_speed: float = 115.0
@export var max_hp: int = 20
@export var contact_damage: int = 12

var _hp: int = 20
var _target: Player
var _pool: NodePool
var _on_killed: Callable
var _alive: bool = false
var _hit_flash_timer: float = 0.0
var _slow_timer: float = 0.0
var _slow_factor: float = 0.0
var _freeze_timer: float = 0.0
var _root_timer: float = 0.0
var _overlapping_player: Player = null


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)


func spawn(pool: NodePool, target: Player, spawn_pos: Vector2, on_killed: Callable) -> void:
	_pool = pool
	_target = target
	_on_killed = on_killed
	_hp = max_hp
	_alive = true
	_hit_flash_timer = 0.0
	_slow_timer = 0.0
	_slow_factor = 0.0
	_freeze_timer = 0.0
	_root_timer = 0.0
	_overlapping_player = null
	global_position = spawn_pos
	set_deferred("monitoring", true)
	set_deferred("monitorable", true)
	queue_redraw()


func activate_from_pool() -> void:
	_alive = false
	_overlapping_player = null


func reset_for_pool() -> void:
	_alive = false
	_hp = max_hp
	_overlapping_player = null
	_hit_flash_timer = 0.0
	_slow_timer = 0.0
	_slow_factor = 0.0
	_freeze_timer = 0.0
	_root_timer = 0.0
	set_deferred("monitoring", false)
	set_deferred("monitorable", false)


func is_alive() -> bool:
	return _alive


func is_frozen() -> bool:
	return _alive and _freeze_timer > 0.0


func apply_knockback(force: Vector2) -> void:
	if _alive:
		global_position += force


func apply_slow(factor: float, duration: float = 1.2) -> void:
	if not _alive:
		return
	_slow_factor = maxf(_slow_factor, clampf(factor, 0.0, 0.75))
	_slow_timer = maxf(_slow_timer, duration)


func apply_freeze(duration: float = 1.6) -> void:
	if not _alive:
		return
	_freeze_timer = maxf(_freeze_timer, duration)
	queue_redraw()


func clear_freeze() -> void:
	if _freeze_timer > 0.0:
		_freeze_timer = 0.0
		queue_redraw()


func apply_root(duration: float = 0.65) -> void:
	if not _alive:
		return
	_root_timer = maxf(_root_timer, duration)
	queue_redraw()


func _physics_process(delta: float) -> void:
	if not _alive or _target == null:
		return

	if _freeze_timer > 0.0:
		_freeze_timer -= delta
		if _freeze_timer <= 0.0:
			queue_redraw()
	if _root_timer > 0.0:
		_root_timer -= delta
		if _root_timer <= 0.0:
			queue_redraw()
	if _slow_timer > 0.0:
		_slow_timer -= delta
		if _slow_timer <= 0.0:
			_slow_factor = 0.0

	if _freeze_timer <= 0.0 and _root_timer <= 0.0:
		var effective_speed: float = move_speed * (1.0 - _slow_factor)
		var to_player: Vector2 = _target.global_position - global_position
		if to_player.length_squared() > 1.0:
			global_position += to_player.normalized() * effective_speed * delta

	if _overlapping_player != null and _freeze_timer <= 0.0:
		_overlapping_player.take_damage(contact_damage)

	if _hit_flash_timer > 0.0:
		_hit_flash_timer -= delta
		if _hit_flash_timer <= 0.0:
			queue_redraw()


func take_damage(amount: int) -> void:
	if not _alive:
		return
	_hp -= amount
	_hit_flash_timer = 0.1
	queue_redraw()
	if _hp <= 0:
		_die()


func _die() -> void:
	if not _alive:
		return
	_alive = false
	if _on_killed.is_valid():
		_on_killed.call(global_position)
	if _pool != null:
		_pool.release.call_deferred(self)


func _on_body_entered(body: Node2D) -> void:
	if body is Player:
		_overlapping_player = body as Player
		if _freeze_timer <= 0.0:
			_overlapping_player.take_damage(contact_damage)


func _on_body_exited(body: Node2D) -> void:
	if body == _overlapping_player:
		_overlapping_player = null


func _draw() -> void:
	draw_circle(Vector2(0, 12), 14.0, Color(0.0, 0.0, 0.0, 0.30))

	var fill: Color = Color(0.88, 0.25, 0.30)
	var border: Color = Color(1.0, 0.65, 0.65)
	if _hit_flash_timer > 0.0:
		fill = Color(1.0, 0.92, 0.85)
	elif _freeze_timer > 0.0:
		fill = Color(0.46, 0.84, 1.0)
		border = Color(0.92, 0.99, 1.0)
	elif _root_timer > 0.0:
		border = Color(0.42, 0.92, 0.45)

	var pts: PackedVector2Array = PackedVector2Array([
		Vector2(0, -16),
		Vector2(16, 0),
		Vector2(0, 16),
		Vector2(-16, 0)
	])
	draw_colored_polygon(pts, fill)
	draw_polyline(PackedVector2Array([pts[0], pts[1], pts[2], pts[3], pts[0]]), border, 2.5)

	draw_circle(Vector2(-5, -2), 2.5, Color(0.15, 0.04, 0.06))
	draw_circle(Vector2(5, -2), 2.5, Color(0.15, 0.04, 0.06))
