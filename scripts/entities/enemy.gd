class_name Enemy
extends Area2D

## 4 düşman tipi:
## - swarm: dengeli kırmızı elmas
## - runner: hızlı turuncu üçgen
## - tank: yüksek canlı mor altıgen
## - elite: dev altın düşman (büyük XP verir)

@export var move_speed: float = 115.0
@export var max_hp: int = 20
@export var contact_damage: int = 12

var kind: String = "swarm"
var xp_value: int = 15

var _hp: int = 20
var _target: Player
var _pool: NodePool
var _damage_num_pool: NodePool
var _death_burst_pool: NodePool
var _sfx: SoundFX
var _on_killed: Callable
var _alive: bool = false
var _hit_flash_timer: float = 0.0
var _slow_timer: float = 0.0
var _slow_factor: float = 0.0
var _freeze_timer: float = 0.0
var _root_timer: float = 0.0
var _base_color: Color = Color(0.88, 0.25, 0.30)
var _border_color: Color = Color(1.0, 0.65, 0.65)
var _overlapping_player: Player = null


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)


func set_fx(damage_num_pool: NodePool, death_burst_pool: NodePool, sfx: SoundFX) -> void:
	_damage_num_pool = damage_num_pool
	_death_burst_pool = death_burst_pool
	_sfx = sfx


func spawn(pool: NodePool, target: Player, spawn_pos: Vector2, on_killed: Callable, p_kind: String = "swarm", hp_scale: float = 1.0) -> void:
	_pool = pool
	_target = target
	_on_killed = on_killed
	kind = p_kind

	match kind:
		"runner":
			move_speed = 185.0
			max_hp = int(round(14.0 * hp_scale))
			contact_damage = 10
			xp_value = 18
			scale = Vector2.ONE * 0.88
			_base_color = Color(1.0, 0.56, 0.16)
			_border_color = Color(1.0, 0.86, 0.55)
		"tank":
			move_speed = 76.0
			max_hp = int(round(58.0 * hp_scale))
			contact_damage = 18
			xp_value = 35
			scale = Vector2.ONE * 1.28
			_base_color = Color(0.58, 0.28, 0.84)
			_border_color = Color(0.86, 0.68, 1.0)
		"elite":
			move_speed = 92.0
			max_hp = int(round(150.0 * hp_scale))
			contact_damage = 22
			xp_value = 95
			scale = Vector2.ONE * 1.62
			_base_color = Color(0.95, 0.72, 0.12)
			_border_color = Color(1.0, 0.96, 0.68)
		_:
			move_speed = 118.0
			max_hp = int(round(22.0 * hp_scale))
			contact_damage = 12
			xp_value = 15
			scale = Vector2.ONE
			_base_color = Color(0.88, 0.25, 0.30)
			_border_color = Color(1.0, 0.65, 0.65)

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
	scale = Vector2.ONE
	set_deferred("monitoring", false)
	set_deferred("monitorable", false)


func is_alive() -> bool:
	return _alive


func is_frozen() -> bool:
	return _alive and _freeze_timer > 0.0


func apply_knockback(force: Vector2) -> void:
	if _alive:
		var resist: float = 0.35 if kind in ["tank", "elite"] else 1.0
		global_position += force * resist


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


func take_damage(amount: int, color: Color = Color.WHITE) -> void:
	if not _alive:
		return
	_hp -= amount
	_hit_flash_timer = 0.09
	queue_redraw()

	if _damage_num_pool != null:
		var dn: DamageNumber = _damage_num_pool.acquire() as DamageNumber
		if dn != null:
			dn.show_number(_damage_num_pool, global_position, amount, color, amount >= 28 or kind == "elite")

	if _hp <= 0:
		_die()
	elif _sfx != null:
		_sfx.play("hit", 0.14)


func _die() -> void:
	if not _alive:
		return
	_alive = false
	if _death_burst_pool != null:
		var burst: DeathBurst = _death_burst_pool.acquire() as DeathBurst
		if burst != null:
			burst.spawn_burst(_death_burst_pool, global_position, _base_color, 10 if kind == "elite" else 6, 1.4 if kind == "elite" else 1.0)
	if _sfx != null:
		_sfx.play("kill" if kind != "elite" else "explosion", 0.15)
	if _target != null and kind in ["tank", "elite"]:
		_target.add_screen_shake(5.0 if kind == "elite" else 2.2)
	if _on_killed.is_valid():
		_on_killed.call(global_position, xp_value, kind == "elite")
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

	var fill: Color = _base_color
	var border: Color = _border_color
	if _hit_flash_timer > 0.0:
		fill = Color(1.0, 0.96, 0.90)
	elif _freeze_timer > 0.0:
		fill = Color(0.46, 0.84, 1.0)
		border = Color(0.92, 0.99, 1.0)
	elif _root_timer > 0.0:
		border = Color(0.42, 0.92, 0.45)

	var pts: PackedVector2Array
	match kind:
		"runner":
			pts = PackedVector2Array([Vector2(0, -16), Vector2(14, 12), Vector2(-14, 12)])
		"tank":
			pts = PackedVector2Array([
				Vector2(0, -17), Vector2(15, -8), Vector2(15, 8),
				Vector2(0, 17), Vector2(-15, 8), Vector2(-15, -8)
			])
		"elite":
			pts = PackedVector2Array([
				Vector2(0, -20), Vector2(16, -9), Vector2(19, 8),
				Vector2(0, 18), Vector2(-19, 8), Vector2(-16, -9)
			])
		_:
			pts = PackedVector2Array([Vector2(0, -16), Vector2(16, 0), Vector2(0, 16), Vector2(-16, 0)])

	draw_colored_polygon(pts, fill)
	var closed: PackedVector2Array = pts.duplicate()
	closed.append(pts[0])
	draw_polyline(closed, border, 2.5)

	draw_circle(Vector2(-5, -2), 2.5, Color(0.15, 0.04, 0.06))
	draw_circle(Vector2(5, -2), 2.5, Color(0.15, 0.04, 0.06))
