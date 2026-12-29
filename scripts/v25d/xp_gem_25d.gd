class_name XpGem25D
extends Node3D

## Pooled glowing XP gem for the 2.5D vertical slice.

signal collected(value: int)

var _pool: Pool3D
var _target: Node3D
var _value: int = 1
var _magnetized: bool = false
var _speed: float = 0.0
var _bob_time: float = 0.0
var _sprite: Sprite3D


func _ready() -> void:
	_sprite = Sprite3D.new()
	_sprite.texture = SpriteArt25D.get_glow_texture()
	_sprite.pixel_size = 0.011
	_sprite.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_sprite.alpha_cut = SpriteBase3D.ALPHA_CUT_DISABLED
	_sprite.shaded = false
	_sprite.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_sprite.render_priority = 1
	add_child(_sprite)


func spawn(pool: Pool3D, target: Node3D, pos: Vector3, value: int = 1) -> void:
	_pool = pool
	_target = target
	_value = maxi(1, value)
	_magnetized = false
	_speed = 0.0
	_bob_time = randf() * TAU
	global_position = Vector3(pos.x, 0.35, pos.z)
	if _value >= 3:
		_sprite.modulate = Color(1.0, 0.85, 0.25, 0.95)
		_sprite.scale = Vector3.ONE * 1.15
	else:
		_sprite.modulate = Color(0.35, 1.0, 0.65, 0.92)
		_sprite.scale = Vector3.ONE * 0.85


func _process(delta: float) -> void:
	if _target == null:
		return
	_bob_time += delta * 5.0
	global_position.y = 0.35 + sin(_bob_time) * 0.08

	var dx := _target.global_position.x - global_position.x
	var dz := _target.global_position.z - global_position.z
	var d_sq := dx * dx + dz * dz

	if not _magnetized and d_sq <= 3.6 * 3.6:
		_magnetized = true
		_speed = 4.5

	if _magnetized:
		_speed = minf(20.0, _speed + 26.0 * delta)
		var dist := sqrt(maxf(0.0001, d_sq))
		global_position.x += (dx / dist) * _speed * delta
		global_position.z += (dz / dist) * _speed * delta
		if dist <= 0.72:
			collected.emit(_value)
			if _pool != null:
				_pool.release(self)


func on_pool_release() -> void:
	_magnetized = false
	_speed = 0.0
	_value = 1
