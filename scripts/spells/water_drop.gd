class_name WaterDrop
extends Area2D

## İlk adım büyüsü: Su Damlası.
## NodePool üzerinden alınır, düşmana çarpınca hasar verip havuza döner.

@export var speed: float = 520.0
@export var damage: int = 12
@export var lifetime: float = 2.0

var _pool: NodePool
var _direction: Vector2 = Vector2.RIGHT
var _life_timer: float = 0.0
var _active: bool = false


func _ready() -> void:
	area_entered.connect(_on_area_entered)


func launch(pool: NodePool, start_pos: Vector2, direction: Vector2, custom_damage: int = -1) -> void:
	_pool = pool
	_direction = direction.normalized()
	_life_timer = lifetime
	_active = true
	if custom_damage > 0:
		damage = custom_damage
	global_position = start_pos
	rotation = _direction.angle()
	set_deferred("monitoring", true)
	set_deferred("monitorable", true)
	queue_redraw()


func activate_from_pool() -> void:
	_active = false


func reset_for_pool() -> void:
	_active = false
	_life_timer = 0.0
	set_deferred("monitoring", false)
	set_deferred("monitorable", false)


func _physics_process(delta: float) -> void:
	if not _active:
		return

	global_position += _direction * speed * delta
	_life_timer -= delta
	if _life_timer <= 0.0:
		_release_self()


func _on_area_entered(area: Area2D) -> void:
	if not _active:
		return
	if area is Enemy:
		var enemy: Enemy = area as Enemy
		if enemy.is_alive():
			enemy.take_damage(damage)
			_release_self()


func _release_self() -> void:
	if not _active:
		return
	_active = false
	if _pool != null:
		_pool.release.call_deferred(self)


func _draw() -> void:
	# İleri (+X) bakan basit su damlası şekli
	var drop_pts: PackedVector2Array = PackedVector2Array([
		Vector2(13, 0),
		Vector2(2, -7),
		Vector2(-7, -5),
		Vector2(-10, 0),
		Vector2(-7, 5),
		Vector2(2, 7)
	])
	draw_colored_polygon(drop_pts, Color(0.26, 0.80, 1.0))
	draw_circle(Vector2(-1, -2), 2.5, Color(0.82, 0.96, 1.0, 0.85))
