class_name GroundMark25D
extends Node3D

## Pooled QuadMesh ground mark (replaces Decal for Android Mobile renderer performance).

var _mesh_instance: MeshInstance3D
var _material: StandardMaterial3D
var _life: float = 0.0
var _max_life: float = 0.5
var _start_scale: float = 1.0
var _end_scale: float = 1.8
var _base_alpha: float = 0.34
var _pool: Pool3D


func _ready() -> void:
	_mesh_instance = MeshInstance3D.new()
	var quad := QuadMesh.new()
	quad.size = Vector2(2.0, 2.0)
	_mesh_instance.mesh = quad
	_mesh_instance.rotation_degrees = Vector3(-90.0, 0.0, 0.0)
	_mesh_instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

	_material = StandardMaterial3D.new()
	_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_material.albedo_texture = SpriteArt25D.get_glow_texture()
	_material.cull_mode = BaseMaterial3D.CULL_BACK
	_material.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	_mesh_instance.material_override = _material
	add_child(_mesh_instance)


func activate(pool: Pool3D, pos: Vector3, color: Color, radius: float, duration: float = 0.45, alpha: float = 0.34, expand_ratio: float = 1.45) -> void:
	_pool = pool
	global_position = Vector3(pos.x, 0.03, pos.z)
	_life = 0.0
	_max_life = maxf(0.05, duration)
	_start_scale = maxf(0.2, radius)
	_end_scale = _start_scale * expand_ratio
	_base_alpha = clampf(alpha, 0.05, 0.45)
	_material.albedo_color = Color(color.r, color.g, color.b, _base_alpha)
	_mesh_instance.scale = Vector3(_start_scale, _start_scale, 1.0)


func _process(delta: float) -> void:
	_life += delta
	var t := clampf(_life / _max_life, 0.0, 1.0)
	var s := lerpf(_start_scale, _end_scale, t)
	_mesh_instance.scale = Vector3(s, s, 1.0)
	var c := _material.albedo_color
	c.a = _base_alpha * (1.0 - t)
	_material.albedo_color = c
	if _life >= _max_life and _pool != null:
		_pool.release(self)


func on_pool_release() -> void:
	_life = 0.0
