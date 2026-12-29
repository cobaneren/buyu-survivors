class_name DamageNumber25D
extends Node3D

## Pooled floating Label3D popup for damage and elemental reactions.

var _pool: Pool3D
var _label: Label3D
var _life: float = 0.0
var _max_life: float = 0.65
var _vel_y: float = 2.4


func _ready() -> void:
	_label = Label3D.new()
	_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_label.no_depth_test = true
	_label.font_size = 42
	_label.outline_size = 8
	_label.outline_modulate = Color(0.04, 0.04, 0.07, 0.95)
	_label.pixel_size = 0.011
	_label.shaded = false
	_label.render_priority = 10
	add_child(_label)


func popup(pool: Pool3D, pos: Vector3, text: String, color: Color, is_reaction: bool = false) -> void:
	_pool = pool
	_life = 0.0
	_max_life = 0.85 if is_reaction else 0.58
	_vel_y = 2.8 if is_reaction else 2.1
	global_position = Vector3(pos.x + randf_range(-0.25, 0.25), 1.65 if is_reaction else 1.25, pos.z + randf_range(-0.2, 0.2))
	_label.text = text
	_label.modulate = color
	_label.font_size = 54 if is_reaction else 40
	_label.scale = Vector3.ONE * (1.2 if is_reaction else 0.95)


func _process(delta: float) -> void:
	_life += delta
	global_position.y += _vel_y * delta
	_vel_y = maxf(0.4, _vel_y - 4.2 * delta)
	var t := clampf(_life / _max_life, 0.0, 1.0)
	_label.modulate.a = 1.0 - t * t
	if _life >= _max_life and _pool != null:
		_pool.release(self)


func on_pool_release() -> void:
	_life = 0.0
