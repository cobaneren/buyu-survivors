class_name Player
extends CharacterBody2D

## Yürüyen büyücü: PC'de klavye, Android'de sanal joystick ile hareket eder.
## SpellLoadout içindeki en fazla 4 büyü slotunu kendi ritimleriyle otomatik ateşler.

signal health_changed(current_hp: int, max_hp: int)
signal died

@export var move_speed: float = 280.0
@export var max_hp: int = 100
@export var cast_speed_mult: float = 1.0
@export var cast_range: float = 650.0
@export var hurt_invulnerability: float = 0.55
@export var pickup_radius: float = 135.0
@export var base_damage: int = 12

var current_hp: int = 100

var _base_move_speed: float = 280.0
var _base_max_hp: int = 100
var _base_cast_speed_mult: float = 1.0
var _base_pickup_radius: float = 135.0
var _base_damage_default: int = 12

var _enemy_pool: NodePool
var _projectile_pool: NodePool
var _pulse_pool: NodePool
var _hazard_pool: NodePool
var _loadout: SpellLoadout
var _joystick: TouchJoystick
var _invuln_timer: float = 0.0
var _facing: Vector2 = Vector2.RIGHT
var _hit_flash_timer: float = 0.0


func _ready() -> void:
	_base_move_speed = move_speed
	_base_max_hp = max_hp
	_base_cast_speed_mult = cast_speed_mult
	_base_pickup_radius = pickup_radius
	_base_damage_default = base_damage


func setup(enemy_pool: NodePool, projectile_pool: NodePool, pulse_pool: NodePool, hazard_pool: NodePool, loadout: SpellLoadout, joystick: TouchJoystick) -> void:
	_enemy_pool = enemy_pool
	_projectile_pool = projectile_pool
	_pulse_pool = pulse_pool
	_hazard_pool = hazard_pool
	_loadout = loadout
	_joystick = joystick


func reset_player() -> void:
	move_speed = _base_move_speed
	max_hp = _base_max_hp
	cast_speed_mult = _base_cast_speed_mult
	pickup_radius = _base_pickup_radius
	base_damage = _base_damage_default
	global_position = Vector2.ZERO
	velocity = Vector2.ZERO
	current_hp = max_hp
	_invuln_timer = 0.0
	_hit_flash_timer = 0.0
	_facing = Vector2.RIGHT
	modulate = Color.WHITE
	health_changed.emit(current_hp, max_hp)
	queue_redraw()


func apply_upgrade(option_id: String) -> void:
	match option_id:
		"cast_speed":
			cast_speed_mult = minf(2.6, cast_speed_mult * 1.16)
		"damage":
			base_damage += 5
		"move_speed":
			move_speed = minf(520.0, move_speed + 35.0)
		"pickup_range":
			pickup_radius = minf(380.0, pickup_radius + 50.0)
		"heal":
			heal(30)


func heal(amount: int) -> void:
	if amount <= 0 or current_hp <= 0:
		return
	current_hp = mini(max_hp, current_hp + amount)
	health_changed.emit(current_hp, max_hp)


func _physics_process(delta: float) -> void:
	var input_vec: Vector2 = _read_move_input()
	velocity = input_vec * move_speed
	move_and_slide()

	if input_vec.length_squared() > 0.01:
		_facing = input_vec.normalized()
		queue_redraw()

	if _invuln_timer > 0.0:
		_invuln_timer -= delta
		modulate.a = 0.5 if int(_invuln_timer * 18.0) % 2 == 0 else 1.0
	else:
		modulate.a = 1.0

	if _hit_flash_timer > 0.0:
		_hit_flash_timer -= delta
		if _hit_flash_timer <= 0.0:
			queue_redraw()

	if _loadout == null:
		return
	for slot: SpellSlot in _loadout.slots:
		slot.cast_timer -= delta
		if slot.cast_timer <= 0.0:
			if _try_cast_slot(slot):
				slot.cast_timer = maxf(0.20, slot.get_base_interval() / cast_speed_mult)
			else:
				slot.cast_timer = 0.12


func take_damage(amount: int) -> void:
	if _invuln_timer > 0.0 or current_hp <= 0:
		return
	current_hp = maxi(0, current_hp - amount)
	_invuln_timer = hurt_invulnerability
	_hit_flash_timer = 0.15
	health_changed.emit(current_hp, max_hp)
	queue_redraw()

	if current_hp == 0:
		died.emit()


func _read_move_input() -> Vector2:
	var vec: Vector2 = Input.get_vector("move_left", "move_right", "move_up", "move_down")
	if _joystick != null and _joystick.get_direction().length_squared() > 0.001:
		vec = _joystick.get_direction()
	if vec.length() > 1.0:
		vec = vec.normalized()
	return vec


func _try_cast_slot(slot: SpellSlot) -> bool:
	if _enemy_pool == null or _projectile_pool == null:
		return false

	var target: Enemy = _find_nearest_enemy()
	if target == null:
		return false

	var drop: WaterDrop = _projectile_pool.acquire() as WaterDrop
	if drop == null:
		return false

	var dir: Vector2 = (target.global_position - global_position).normalized()
	if dir.length_squared() < 0.001:
		dir = _facing
	_facing = dir
	drop.launch(
		_projectile_pool,
		global_position + dir * 20.0,
		dir,
		slot.element_id,
		slot.tier,
		base_damage,
		_loadout,
		_enemy_pool,
		_pulse_pool,
		_hazard_pool,
		0
	)
	queue_redraw()
	return true


func _find_nearest_enemy() -> Enemy:
	var best: Enemy = null
	var best_dist_sq: float = cast_range * cast_range
	for node: Node in _enemy_pool.get_active_nodes():
		var enemy: Enemy = node as Enemy
		if enemy == null or not enemy.is_alive():
			continue
		var dist_sq: float = global_position.distance_squared_to(enemy.global_position)
		if dist_sq < best_dist_sq:
			best_dist_sq = dist_sq
			best = enemy
	return best


func _draw() -> void:
	draw_circle(Vector2(0, 14), 18.0, Color(0.0, 0.0, 0.0, 0.35))

	var body_color: Color = Color(1.0, 0.45, 0.45) if _hit_flash_timer > 0.0 else Color(0.24, 0.56, 0.92)
	draw_circle(Vector2.ZERO, 18.0, body_color)
	draw_arc(Vector2.ZERO, 18.0, 0.0, TAU, 24, Color(0.72, 0.88, 1.0), 2.0)

	var hat_points: PackedVector2Array = PackedVector2Array([
		Vector2(0, -34),
		Vector2(-15, -4),
		Vector2(15, -4)
	])
	draw_colored_polygon(hat_points, Color(0.45, 0.33, 0.88))
	draw_line(Vector2(-18, -4), Vector2(18, -4), Color(0.68, 0.58, 1.0), 4.0)

	var tip: Vector2 = _facing * 26.0
	draw_line(_facing * 10.0, tip, Color(0.85, 0.72, 0.48), 3.0)
	var orb_color: Color = _loadout.get_primary_color() if _loadout != null else Color(0.35, 0.88, 1.0)
	draw_circle(tip, 5.0, orb_color)
