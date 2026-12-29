class_name OrbitStone
extends Node2D

## Toprak elementi için oyuncu etrafında sürekli dönen koruyucu kayalar.
## Düşmanlara temas edince ağır hasar + yavaşlatma + geri itme uygular.

var _player: Player
var _enemy_pool: NodePool
var _pulse_pool: NodePool
var _sfx: SoundFX
var _tier: int = 1
var _angle: float = 0.0
var _hit_cooldowns: Dictionary = {}


func setup(player: Player, enemy_pool: NodePool, pulse_pool: NodePool, sfx: SoundFX) -> void:
	_player = player
	_enemy_pool = enemy_pool
	_pulse_pool = pulse_pool
	_sfx = sfx


func set_tier(tier: int) -> void:
	_tier = tier
	visible = tier > 0
	queue_redraw()


func reset_orbit() -> void:
	_tier = 0
	_hit_cooldowns.clear()
	visible = false


func _physics_process(delta: float) -> void:
	if _tier <= 0 or _player == null or _enemy_pool == null:
		return

	global_position = _player.global_position
	var rot_speed: float = 2.6 + float(_tier) * 0.45
	_angle += rot_speed * delta

	var keys_to_erase: Array = []
	for k in _hit_cooldowns.keys():
		var left: float = float(_hit_cooldowns[k]) - delta
		if left <= 0.0:
			keys_to_erase.append(k)
		else:
			_hit_cooldowns[k] = left
	for k in keys_to_erase:
		_hit_cooldowns.erase(k)

	var count: int = 1 + _tier  # Lv1: 2, Lv2: 3, Lv3: 4 kaya
	var orbit_r: float = 82.0 + float(_tier - 1) * 18.0
	var stone_r: float = 16.0 + float(_tier - 1) * 5.0
	var hit_r_sq: float = (stone_r + 16.0) * (stone_r + 16.0)
	var dmg: int = int(round(float(_player.base_damage) * (1.1 + 0.4 * float(_tier))))

	for i: int in range(count):
		var ang: float = _angle + (float(i) * TAU / float(count))
		var stone_world: Vector2 = global_position + Vector2.from_angle(ang) * orbit_r
		for node: Node in _enemy_pool.get_active_nodes():
			var enemy: Enemy = node as Enemy
			if enemy == null or not enemy.is_alive():
				continue
			var eid: int = enemy.get_instance_id()
			if _hit_cooldowns.has(eid):
				continue
			if stone_world.distance_squared_to(enemy.global_position) <= hit_r_sq:
				_hit_cooldowns[eid] = 0.42
				enemy.take_damage(dmg)
				if enemy.is_alive():
					var away: Vector2 = (enemy.global_position - global_position).normalized()
					enemy.apply_knockback(away * (28.0 + 12.0 * float(_tier)))
					enemy.apply_slow(0.35 + 0.1 * float(_tier), 1.0)
				if _sfx != null:
					_sfx.play("hit", 0.12)
				if _pulse_pool != null:
					var pulse: SpellPulse = _pulse_pool.acquire() as SpellPulse
					if pulse != null:
						pulse.trigger(_pulse_pool, stone_world, stone_r * 1.8, Color(0.84, 0.66, 0.38, 0.7), false, 0.22)

	queue_redraw()


func _draw() -> void:
	if _tier <= 0:
		return
	var count: int = 1 + _tier
	var orbit_r: float = 82.0 + float(_tier - 1) * 18.0
	var stone_r: float = 16.0 + float(_tier - 1) * 5.0
	draw_arc(Vector2.ZERO, orbit_r, 0.0, TAU, 40, Color(0.76, 0.56, 0.34, 0.18), 2.0)
	for i: int in range(count):
		var ang: float = _angle + (float(i) * TAU / float(count))
		var p: Vector2 = Vector2.from_angle(ang) * orbit_r
		draw_circle(p, stone_r, Color(0.68, 0.50, 0.30))
		draw_arc(p, stone_r, 0.0, TAU, 10, Color(0.92, 0.80, 0.58), 2.5)
