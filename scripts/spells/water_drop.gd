class_name WaterDrop
extends Area2D

## Ana büyü mermisi (havuzlu).
## 4 temel element + 6 karışım elementinin (Buz, Elektrik, Lav, Kaynar Girdap, Kum, Sarmaşık)
## şeklini, rengini ve doğal etkilerini ElementRegistry verisine göre uygular.
## En fazla SpellRecipe.MAX_CHAIN_TRIGGERS (6) kez tetiklenir.

@export var speed: float = 520.0
@export var damage: int = 12
@export var lifetime: float = 2.0

var _pool: NodePool
var _enemy_pool: NodePool
var _pulse_pool: NodePool
var _hazard_pool: NodePool
var _recipe: SpellRecipe
var _direction: Vector2 = Vector2.RIGHT
var _life_timer: float = 0.0
var _active: bool = false
var _chain_depth: int = 0
var _pierce_left: int = 0
var _element_id: String = "water"
var _element_effect: String = "flow"
var _element_tier: int = 1
var _element_color: Color = Color(0.24, 0.78, 1.0)
var _element_accent: Color = Color(0.82, 0.96, 1.0)
var _aoe_radius: float = 0.0
var _knockback: float = 0.0
var _slow_factor: float = 0.0
var _electric_jumps_left: int = 0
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
	ignore_enemy: Enemy = null,
	hazard_pool: NodePool = null
) -> void:
	_pool = pool
	_enemy_pool = enemy_pool
	_pulse_pool = pulse_pool
	_hazard_pool = hazard_pool
	_recipe = recipe
	_direction = direction.normalized()
	_chain_depth = chain_depth
	_hit_enemies.clear()
	if ignore_enemy != null:
		_hit_enemies.append(ignore_enemy)

	_element_id = _recipe.element_id if _recipe != null else "water"
	_element_tier = _recipe.element_tier if _recipe != null else 1
	var el_data: Dictionary = ElementRegistry.get_element(_element_id)
	var tier_data: Dictionary = ElementRegistry.get_tier_data(_element_id, _element_tier)

	_element_effect = str(el_data.get("effect", "flow"))
	_element_color = el_data.get("color", Color(0.24, 0.78, 1.0)) as Color
	_element_accent = el_data.get("accent", Color(0.82, 0.96, 1.0)) as Color
	speed = float(tier_data.get("speed", 520.0))
	_pierce_left = int(tier_data.get("pierce", 0))
	_aoe_radius = float(tier_data.get("aoe_radius", 0.0))
	_knockback = float(tier_data.get("knockback", 0.0))
	_slow_factor = float(tier_data.get("slow", 0.0))

	_electric_jumps_left = 0
	if _element_effect == "electric":
		_electric_jumps_left = mini(SpellRecipe.MAX_CHAIN_TRIGGERS - _chain_depth, 2 + _element_tier)

	var base_dmg: int = custom_damage if custom_damage > 0 else damage
	var dmg_mult: float = float(tier_data.get("damage_mult", 1.0))
	var size_scale: float = float(tier_data.get("scale", 1.0))

	if _recipe != null and _recipe.has_modifier("grow"):
		size_scale *= 1.40
		dmg_mult *= 1.30
		_aoe_radius *= 1.25

	damage = maxi(4, int(round(float(base_dmg) * dmg_mult)))
	scale = Vector2.ONE * size_scale
	_life_timer = lifetime if chain_depth == 0 else lifetime * 0.65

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
	_pierce_left = 0
	_aoe_radius = 0.0
	_knockback = 0.0
	_slow_factor = 0.0
	_electric_jumps_left = 0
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
			_apply_element_aoe(global_position, null)
			_try_spawn_hazard(global_position)
			_trigger_shape_modifiers(global_position, null, _chain_depth + 1)
		_release_self()


func _on_area_entered(area: Area2D) -> void:
	if not _active or not (area is Enemy):
		return
	var enemy: Enemy = area as Enemy
	if not enemy.is_alive() or _hit_enemies.has(enemy):
		return

	_hit_enemies.append(enemy)
	var was_alive: bool = enemy.is_alive()
	var was_frozen: bool = enemy.is_frozen()
	enemy.take_damage(damage)

	var hit_pos: Vector2 = enemy.global_position

	# --- Buz: dondurur, donan düşman kırılır ---
	if _element_effect == "ice":
		if was_frozen:
			enemy.clear_freeze()
			_apply_ice_shatter(hit_pos, enemy)
		elif enemy.is_alive():
			enemy.apply_freeze(1.5 + 0.35 * float(_element_tier))

	if _knockback > 0.0 and enemy.is_alive():
		enemy.apply_knockback(_direction * _knockback)
	if _slow_factor > 0.0 and enemy.is_alive():
		enemy.apply_slow(_slow_factor, 1.4)
	if _element_effect == "vine" and enemy.is_alive():
		enemy.apply_root(0.75 + 0.2 * float(_element_tier))

	var killed_enemy: bool = was_alive and not enemy.is_alive()

	# --- Kalıcı alanlar: Lav, Kaynar Girdap, Kum, Sarmaşık ---
	if _element_effect in ["lava", "vortex", "sand", "vine"]:
		_try_spawn_hazard(hit_pos)
	elif _aoe_radius > 0.0:
		_apply_element_aoe(hit_pos, enemy)

	# --- Genel Tetikleyiciler (Seçenek A) ---
	if _recipe != null and _recipe.has_trigger("on_hit") and _can_chain():
		_trigger_shape_modifiers(hit_pos, enemy, _chain_depth + 1)

	if killed_enemy and _recipe != null and _recipe.has_trigger("on_kill") and _can_chain():
		_trigger_on_kill_burst(hit_pos, enemy, _chain_depth + 1)

	# --- Elektrik: doğal düşmanlar arası sıçrama (max 6 zincir) ---
	if _element_effect == "electric" and _electric_jumps_left > 0 and _can_chain():
		var next_target: Enemy = _find_next_enemy(hit_pos, enemy)
		if next_target != null:
			_electric_jumps_left -= 1
			_chain_depth += 1
			_spawn_pulse(hit_pos, 46.0, Color(_element_color.r, _element_color.g, _element_color.b, 0.90), false)
			_direction = (next_target.global_position - hit_pos).normalized()
			rotation = _direction.angle()
			_life_timer = maxf(_life_timer, 0.85)
			return

	if _pierce_left > 0:
		_pierce_left -= 1
		return

	_release_self()


func _can_chain() -> bool:
	return _chain_depth < SpellRecipe.MAX_CHAIN_TRIGGERS


func _apply_ice_shatter(origin: Vector2, ignore_enemy: Enemy) -> void:
	var radius: float = maxf(95.0, _aoe_radius * 1.25)
	_spawn_pulse(origin, radius, Color(0.75, 0.95, 1.0, 0.95), false)
	if _enemy_pool == null:
		return
	var shatter_dmg: int = maxi(8, int(round(float(damage) * 1.15)))
	var r_sq: float = radius * radius
	for node: Node in _enemy_pool.get_active_nodes():
		var enemy: Enemy = node as Enemy
		if enemy == null or not enemy.is_alive() or enemy == ignore_enemy:
			continue
		if origin.distance_squared_to(enemy.global_position) <= r_sq:
			enemy.take_damage(shatter_dmg)


func _try_spawn_hazard(origin: Vector2) -> void:
	if _hazard_pool == null:
		return
	var hz: HazardZone = _hazard_pool.acquire() as HazardZone
	if hz == null:
		return
	var dur: float = 2.6 if _element_effect != "sand" else 4.2
	var tick_dmg: int = maxi(4, int(round(float(damage) * 0.35)))
	var radius: float = maxf(76.0, _aoe_radius)
	hz.activate(_hazard_pool, _enemy_pool, origin, _element_effect, radius, tick_dmg, dur, _element_color, _element_accent)


func _apply_element_aoe(origin: Vector2, ignore_enemy: Enemy) -> void:
	if _aoe_radius <= 0.0:
		return
	_spawn_pulse(origin, _aoe_radius, Color(_element_color.r, _element_color.g, _element_color.b, 0.85), false)
	if _enemy_pool == null:
		return

	var splash_dmg: int = maxi(3, int(round(float(damage) * 0.60)))
	var r_sq: float = _aoe_radius * _aoe_radius
	for node: Node in _enemy_pool.get_active_nodes():
		var enemy: Enemy = node as Enemy
		if enemy == null or not enemy.is_alive() or enemy == ignore_enemy:
			continue
		if origin.distance_squared_to(enemy.global_position) <= r_sq:
			enemy.take_damage(splash_dmg)
			if _slow_factor > 0.0 and enemy.is_alive():
				enemy.apply_slow(_slow_factor, 1.1)
			if _knockback > 0.0 and enemy.is_alive():
				var away: Vector2 = (enemy.global_position - origin).normalized()
				enemy.apply_knockback(away * (_knockback * 0.55))


func _trigger_shape_modifiers(origin: Vector2, ignore_enemy: Enemy, next_depth: int) -> void:
	if _recipe == null or next_depth > SpellRecipe.MAX_CHAIN_TRIGGERS:
		return
	if _recipe.has_modifier("split"):
		_spawn_split_projectiles(origin, ignore_enemy, next_depth)


func _spawn_split_projectiles(origin: Vector2, ignore_enemy: Enemy, next_depth: int) -> void:
	if _pool == null or next_depth > SpellRecipe.MAX_CHAIN_TRIGGERS:
		return
	var angles: Array[float] = [-0.40, 0.40]
	var child_dmg: int = maxi(4, int(round(float(damage) * 0.62)))
	for offset: float in angles:
		var child: WaterDrop = _pool.acquire() as WaterDrop
		if child == null:
			continue
		var dir: Vector2 = _direction.rotated(offset)
		child.launch(_pool, origin + dir * 16.0, dir, child_dmg, _recipe, _enemy_pool, _pulse_pool, next_depth, ignore_enemy, _hazard_pool)


func _trigger_on_kill_burst(origin: Vector2, killed: Enemy, next_depth: int) -> void:
	if _pool == null or next_depth > SpellRecipe.MAX_CHAIN_TRIGGERS:
		return
	var target: Enemy = _find_next_enemy(origin, killed)
	var dir: Vector2 = (target.global_position - origin).normalized() if target != null else _direction
	var child: WaterDrop = _pool.acquire() as WaterDrop
	if child != null:
		child.launch(_pool, origin + dir * 14.0, dir, maxi(5, int(round(float(damage) * 0.78))), _recipe, _enemy_pool, _pulse_pool, next_depth, killed, _hazard_pool)


func _find_next_enemy(origin: Vector2, exclude: Enemy) -> Enemy:
	if _enemy_pool == null:
		return null
	var best: Enemy = null
	var best_dist_sq: float = 400.0 * 400.0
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
	match _element_id:
		"fire", "lava":
			draw_circle(Vector2.ZERO, 10.5, _element_color)
			draw_circle(Vector2(2, 0), 5.5, _element_accent)
		"electric":
			var bolt: PackedVector2Array = PackedVector2Array([
				Vector2(15, 0), Vector2(2, -7), Vector2(4, -1),
				Vector2(-12, -5), Vector2(-3, 2), Vector2(-6, 8)
			])
			draw_colored_polygon(bolt, _element_color)
			draw_line(Vector2(-8, 0), Vector2(12, 0), _element_accent, 2.0)
		"ice":
			var shard: PackedVector2Array = PackedVector2Array([
				Vector2(15, 0), Vector2(0, -8), Vector2(-12, 0), Vector2(0, 8)
			])
			draw_colored_polygon(shard, _element_color)
			draw_polyline(PackedVector2Array([shard[0], shard[1], shard[2], shard[3], shard[0]]), _element_accent, 2.0)
		"earth", "sand":
			var rock: PackedVector2Array = PackedVector2Array([
				Vector2(11, -3), Vector2(5, -10), Vector2(-7, -9),
				Vector2(-11, 2), Vector2(-4, 10), Vector2(8, 8)
			])
			draw_colored_polygon(rock, _element_color)
			draw_polyline(PackedVector2Array([rock[0], rock[1], rock[2], rock[3], rock[4], rock[5], rock[0]]), _element_accent, 2.0)
		"wind", "vine":
			var blade: PackedVector2Array = PackedVector2Array([
				Vector2(15, 0), Vector2(-4, -9), Vector2(-10, 0), Vector2(-4, 9)
			])
			draw_colored_polygon(blade, _element_color)
			draw_line(Vector2(-8, 0), Vector2(12, 0), _element_accent, 2.0)
		"vortex":
			draw_circle(Vector2.ZERO, 10.5, _element_color)
			draw_arc(Vector2.ZERO, 7.0, 0.0, TAU * 0.75, 16, _element_accent, 2.5)
		_:
			var drop_pts: PackedVector2Array = PackedVector2Array([
				Vector2(13, 0), Vector2(2, -7), Vector2(-7, -5),
				Vector2(-10, 0), Vector2(-7, 5), Vector2(2, 7)
			])
			draw_colored_polygon(drop_pts, _element_color)
			draw_circle(Vector2(-1, -2), 2.5, _element_accent)
