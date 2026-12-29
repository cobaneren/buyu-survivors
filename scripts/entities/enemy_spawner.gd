class_name EnemySpawner
extends Node

## Oyuncu etrafında kamera dışından düzenli aralıklarla düşman üretir (NodePool ile).

@export var spawn_interval: float = 1.05
@export var min_spawn_interval: float = 0.38
@export var spawn_distance: float = 680.0
@export var max_active_enemies: int = 80

var _player: Player
var _enemy_pool: NodePool
var _on_enemy_killed: Callable
var _spawn_timer: float = 0.6
var _difficulty_time: float = 0.0


func setup(player: Player, enemy_pool: NodePool, on_enemy_killed: Callable) -> void:
	_player = player
	_enemy_pool = enemy_pool
	_on_enemy_killed = on_enemy_killed


func reset_spawner() -> void:
	_spawn_timer = 0.45
	_difficulty_time = 0.0


func _process(delta: float) -> void:
	if _player == null or _enemy_pool == null:
		return

	_difficulty_time += delta
	_spawn_timer -= delta
	if _spawn_timer > 0.0:
		return

	var current_interval: float = maxf(min_spawn_interval, spawn_interval - _difficulty_time * 0.008)
	_spawn_timer = current_interval

	if _enemy_pool.get_active_count() >= max_active_enemies:
		return

	var enemy: Enemy = _enemy_pool.acquire() as Enemy
	if enemy == null:
		return

	var angle: float = randf() * TAU
	var vp_half: float = get_viewport().get_visible_rect().size.length() * 0.52
	var radius: float = maxf(spawn_distance, vp_half + 60.0)
	var pos: Vector2 = _player.global_position + Vector2.from_angle(angle) * radius
	enemy.spawn(_enemy_pool, _player, pos, _on_enemy_killed)
