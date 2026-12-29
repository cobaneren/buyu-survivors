class_name EnemySpawner
extends Node

## Zamanla ölçeklenen 4 düşman tipi üretici (swarm, runner, tank, elite).

@export var spawn_interval: float = 0.95
@export var min_spawn_interval: float = 0.30
@export var spawn_distance: float = 680.0
@export var max_active_enemies: int = 95

var _player: Player
var _enemy_pool: NodePool
var _damage_num_pool: NodePool
var _death_burst_pool: NodePool
var _sfx: SoundFX
var _on_enemy_killed: Callable
var _spawn_timer: float = 0.5
var _elite_timer: float = 30.0
var _difficulty_time: float = 0.0


func setup(player: Player, enemy_pool: NodePool, damage_num_pool: NodePool, death_burst_pool: NodePool, sfx: SoundFX, on_enemy_killed: Callable) -> void:
	_player = player
	_enemy_pool = enemy_pool
	_damage_num_pool = damage_num_pool
	_death_burst_pool = death_burst_pool
	_sfx = sfx
	_on_enemy_killed = on_enemy_killed


func reset_spawner() -> void:
	_spawn_timer = 0.35
	_elite_timer = 30.0
	_difficulty_time = 0.0


func _process(delta: float) -> void:
	if _player == null or _enemy_pool == null:
		return

	_difficulty_time += delta
	_elite_timer -= delta
	if _elite_timer <= 0.0:
		_elite_timer = 32.0
		_spawn_enemy("elite")

	_spawn_timer -= delta
	if _spawn_timer > 0.0:
		return

	var current_interval: float = maxf(min_spawn_interval, spawn_interval - _difficulty_time * 0.008)
	_spawn_timer = current_interval

	if _enemy_pool.get_active_count() >= max_active_enemies:
		return

	var roll: float = randf()
	var kind: String = "swarm"
	if _difficulty_time > 18.0 and roll < 0.24:
		kind = "runner"
	elif _difficulty_time > 35.0 and roll < 0.40:
		kind = "tank"
	_spawn_enemy(kind)


func _spawn_enemy(kind: String) -> void:
	var enemy: Enemy = _enemy_pool.acquire() as Enemy
	if enemy == null:
		return
	enemy.set_fx(_damage_num_pool, _death_burst_pool, _sfx)
	var hp_scale: float = 1.0 + _difficulty_time * 0.012
	var angle: float = randf() * TAU
	var vp_half: float = get_viewport().get_visible_rect().size.length() * 0.52
	var radius: float = maxf(spawn_distance, vp_half + 60.0)
	var pos: Vector2 = _player.global_position + Vector2.from_angle(angle) * radius
	enemy.spawn(_enemy_pool, _player, pos, _on_enemy_killed, kind, hp_scale)
