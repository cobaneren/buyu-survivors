class_name WaterDrop
extends Area2D

## İlk adım büyüsü: Su Damlası.
## Adım 3: Çekirdek + Tetikleyici + Dönüştürücü altyapısı ve en fazla 6 tetikleme zincir sınırı.
## NodePool üzerinden alınır ve sıfırlanarak geri döner.

@export var speed: float = 520.0
@export var damage: int = 12
@export var lifetime: float = 2.0

var _pool: NodePool
var _enemy_pool: NodePool
var _pulse_pool: NodePool
var _recipe: SpellRecipe
var _direction: Vector2 = Vector2.RIGHT
var _life_timer: float = 0.0
var _active: bool = false
var _chain_depth: int = 0
var _bounces_left: int = 0
var _hit_enemies: Array[Enemy] = []


func _ready() -> void:
	area_entered.connect(_on_area_entered)


func launch(
	pool: NodePool,
	start_pos: Vector2,
	direction: Vector2,
	custom_damage: int = -1,
	recipe: SpellRecipe = null,
	enemy_pool: NodePool = null,
	pulse_pool: NodePool = null,
	chain_depth: int = 0,
	ignore_enemy: Enemy = null
) -> void:
	_pool = pool
	_enemy_pool = enemy_pool
	_pulse_pool = pulse_pool
	_recipe = recipe
	_direction = direction.normalized()
	_life_timer = lifetime if chain_depth == 0 else lifetime * 0.65
	_chain_depth = chain_depth
	_hit_enemies.clear()
	if ignore_enemy != null:
		_hit_enemies.append(ignore_enemy)

	var base_dmg: int = custom_damage if custom_damage > 0 else damage
	var grow_scale: float = 1.0
	if _recipe != null and _recipe.has_modifier("grow"):
		grow_scale = 1.55
		base_dmg = int(round(float(base_dmg) * 1.35))

	damage = base_dmg
	scale = Vector2.ONE * grow_scale
	_bounces_left = 1 if (_recipe != null and _recipe.has_trigger("on_bounce") and _chain_depth < SpellRecipe.MAX_CHAIN_TRIGGERS) else 0

	_active = true
	global_position = start_pos
	rotation = _direction.angle()
	set_deferred("monitoring", true)
	set_deferred("monitorable", true)
	queue_redraw()


func activate_from_pool() -> void:
	_active = false
	_hit_enemies.clear()


func reset_for_pool() -> void:
	_active = false
	_life_timer = 0.0
	_chain_depth = 0
	_bounces_left = 0
	_hit_enemies.clear()
	scale = Vector2.ONE
	set_deferred("monitoring", false)
	set_deferred("monitorable", false)


func _physics_process(delta: float) -> void:
	if not _active:
		return

	global_position += _direction * speed * delta
	_life_timer -= delta
	if _life_timer <= 0.0:
		if _recipe != null and _recipe.has_trigger("on_expire") and _can_chain():
			_execute_modifiers(global_position, null, _chain_depth + 1)
		_release_self()


func _on_area_entered(area: Area2D) -> void:
	if not _active:
		return
	if not (area is Enemy):
		return
	var enemy: Enemy = area as Enemy
	if not enemy.is_alive() or _hit_enemies.has(enemy):
		return

	_hit_enemies.append(enemy)
	var was_alive: bool = enemy.is_alive()
	enemy.take_damage(damage)
	var killed_enemy: bool = was_alive and not enemy.is_alive()

	var hit_pos: Vector2 = enemy.global_position

	# Çarpınca tetikleyicisi
	if _recipe != null and _recipe.has_trigger("on_hit") and _can_chain():
		_execute_modifiers(hit_pos, enemy, _chain_depth + 1)

	# Düşman ölünce tetikleyicisi
	if killed_enemy and _recipe != null and _recipe.has_trigger("on_kill") and _can_chain():
		_trigger_on_kill_burst(hit_pos, enemy, _chain_depth + 1)

	# Sekince tetikleyicisi
	if _bounces_left > 0 and _can_chain():
		var next_target: Enemy = _find_next_enemy(hit_pos, enemy)
		if next_target != null:
			_bounces_left -= 1
			_chain_depth += 1
			_direction = (next_target.global_position - hit_pos).normalized()
			rotation = _direction.angle()
			_life_timer = maxf(_life_timer, 0.9)
			_execute_modifiers(hit_pos, enemy, _chain_depth)
			return

	_release_self()


func _can_chain() -> bool:
	return _chain_depth < SpellRecipe.MAX_CHAIN_TRIGGERS


func _execute_modifiers(origin: Vector2, ignore_enemy: Enemy, next_depth: int) -> void:
	if _recipe == null or next_depth > SpellRecipe.MAX_CHAIN_TRIGGERS:
		return

	if _recipe.has_modifier("explode"):
		_apply_explode(origin, ignore_enemy)
	if _recipe.has_modifier("pull"):
		_apply_pull(origin)
	if _recipe.has_modifier("split"):
		_spawn_split_projectiles(origin, ignore_enemy, next_depth)


func _apply_explode(origin: Vector2, ignore_enemy: Enemy) -> void:
	var radius: float = 95.0 * (1.25 if _recipe.has_modifier("grow") else 1.0)
	var splash_dmg: int = maxi(4, int(round(float(damage) * 0.65)))
	_spawn_pulse(origin, radius, Color(1.0, 0.48, 0.20, 0.90), false)

	if _enemy_pool == null:
		return
	var r_sq: float = radius * radius
	for node: Node in _enemy_pool.get_active_nodes():
		var enemy: Enemy = node as Enemy
		if enemy == null or not enemy.is_alive() or enemy == ignore_enemy:
			continue
		if origin.distance_squared_to(enemy.global_position) <= r_sq:
			enemy.take_damage(splash_dmg)


func _apply_pull(origin: Vector2) -> void:
	var radius: float = 155.0 * (1.20 if _recipe.has_modifier("grow") else 1.0)
	_spawn_pulse(origin, radius, Color(0.68, 0.45, 1.0, 0.85), true)

	if _enemy_pool == null:
		return
	var r_sq: float = radius * radius
	for node: Node in _enemy_pool.get_active_nodes():
		var enemy: Enemy = node as Enemy
		if enemy == null or not enemy.is_alive():
			continue
		var dist_sq: float = origin.distance_squared_to(enemy.global_position)
		if dist_sq <= r_sq and dist_sq > 100.0:
			var to_center: Vector2 = (origin - enemy.global_position).normalized()
			enemy.global_position += to_center * 48.0


func _spawn_split_projectiles(origin: Vector2, ignore_enemy: Enemy, next_depth: int) -> void:
	if _pool == null or next_depth > SpellRecipe.MAX_CHAIN_TRIGGERS:
		return
	var angles: Array[float] = [-0.42, 0.42]
	var child_dmg: int = maxi(4, int(round(float(damage) * 0.65)))
	for offset: float in angles:
		var child: WaterDrop = _pool.acquire() as WaterDrop
		if child == null:
			continue
		var dir: Vector2 = _direction.rotated(offset)
		child.launch(_pool, origin + dir * 16.0, dir, child_dmg, _recipe, _enemy_pool, _pulse_pool, next_depth, ignore_enemy)


func _trigger_on_kill_burst(origin: Vector2, killed: Enemy, next_depth: int) -> void:
	if _pool == null or next_depth > SpellRecipe.MAX_CHAIN_TRIGGERS:
		return
	var target: Enemy = _find_next_enemy(origin, killed)
	var dir: Vector2 = _direction
	if target != null:
		dir = (target.global_position - origin).normalized()
	var child: WaterDrop = _pool.acquire() as WaterDrop
	if child != null:
		child.launch(_pool, origin + dir * 14.0, dir, maxi(5, int(round(float(damage) * 0.8))), _recipe, _enemy_pool, _pulse_pool, next_depth, killed)


func _find_next_enemy(origin: Vector2, exclude: Enemy) -> Enemy:
	if _enemy_pool == null:
		return null
	var best: Enemy = null
	var best_dist_sq: float = 380.0 * 380.0
	for node: Node in _enemy_pool.get_active_nodes():
		var enemy: Enemy = node as Enemy
		if enemy == null or not enemy.is_alive() or enemy == exclude or _hit_enemies.has(enemy):
			continue
		var d_sq: float = origin.distance_squared_to(enemy.global_position)
		if d_sq < best_dist_sq:
			best_dist_sq = d_sq
			best = enemy
	return best


func _spawn_pulse(pos: Vector2, radius: float, color: Color, inward: bool) -> void:
	if _pulse_pool == null:
		return
	var pulse: SpellPulse = _pulse_pool.acquire() as SpellPulse
	if pulse != null:
		pulse.trigger(_pulse_pool, pos, radius, color, inward)


func _release_self() -> void:
	if not _active:
		return
	_active = false
	if _pool != null:
		_pool.release.call_deferred(self)


func _draw() -> void:
	var drop_pts: PackedVector2Array = PackedVector2Array([
		Vector2(13, 0),
		Vector2(2, -7),
		Vector2(-7, -5),
		Vector2(-10, 0),
		Vector2(-7, 5),
		Vector2(2, 7)
	])
	var body_color: Color = Color(0.26, 0.80, 1.0) if _chain_depth == 0 else Color(0.42, 0.92, 0.98)
	draw_colored_polygon(drop_pts, body_color)
	draw_circle(Vector2(-1, -2), 2.5, Color(0.85, 0.98, 1.0, 0.88))
