class_name SpellEffect25D
extends Node3D

## Pooled 2.5D area spell effect supporting SKY_STRIKE (Fire) and ZONE (Earth).
## Guarantees exact visual ring radius == gameplay damage radius.

signal triggered(center: Vector3, def: SpellDefinition, world_radius: float, damage_mult: float)

enum Mode { SKY_STRIKE, ZONE }

var _pool: Pool3D
var _def: SpellDefinition
var _mode: Mode = Mode.SKY_STRIKE
var _elapsed: float = 0.0
var _windup: float = 0.18
var _duration: float = 0.52
var _impact_done: bool = false
var _damage_mult: float = 1.0
var _world_radius: float = 2.0

var _ring: MeshInstance3D
var _ring_mat: StandardMaterial3D
var _pillar: MeshInstance3D
var _pillar_mat: StandardMaterial3D


func _ready() -> void:
	_ring = MeshInstance3D.new()
	var quad := QuadMesh.new()
	# QuadMesh size 2x2 has unit radius = 1.0 when scale.x == scale.y == 1.0
	quad.size = Vector2(2.0, 2.0)
	_ring.mesh = quad
	_ring.rotation_degrees = Vector3(-90.0, 0.0, 0.0)
	_ring.position = Vector3(0.0, 0.04, 0.0)
	_ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_ring_mat = StandardMaterial3D.new()
	_ring_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_ring_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_ring_mat.albedo_texture = SpriteArt25D.get_glow_texture()
	_ring_mat.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	_ring.material_override = _ring_mat
	add_child(_ring)

	_pillar = MeshInstance3D.new()
	var cyl := CylinderMesh.new()
	cyl.top_radius = 0.38
	cyl.bottom_radius = 0.72
	cyl.height = 7.5
	cyl.radial_segments = 14
	_pillar.mesh = cyl
	_pillar.position = Vector3(0.0, 3.75, 0.0)
	_pillar.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_pillar_mat = StandardMaterial3D.new()
	_pillar_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_pillar_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_pillar_mat.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	_pillar.material_override = _pillar_mat
	add_child(_pillar)


func activate(pool: Pool3D, mode: Mode, center: Vector3, def: SpellDefinition, world_radius: float, damage_mult: float = 1.0) -> void:
	_pool = pool
	_mode = mode
	_def = def
	_world_radius = maxf(1.2, world_radius)
	_damage_mult = damage_mult
	_elapsed = 0.0
	_impact_done = false
	global_position = Vector3(center.x, 0.0, center.z)

	_ring.scale = Vector3(_world_radius * 0.4, _world_radius * 0.4, 1.0)
	_ring_mat.albedo_color = Color(def.color.r, def.color.g, def.color.b, 0.32)

	if mode == Mode.SKY_STRIKE:
		_windup = 0.18
		_duration = 0.52
		_pillar.visible = true
		_pillar.position = Vector3(0.0, 9.0, 0.0)
		_pillar.scale = Vector3(_world_radius * 0.48, 1.0, _world_radius * 0.48)
		_pillar_mat.albedo_color = Color(def.color.r, def.color.g, def.color.b, 0.56)
	else:
		_windup = 0.03
		_duration = 0.42
		_pillar.visible = false


func _process(delta: float) -> void:
	if _def == null:
		return
	_elapsed += delta

	if not _impact_done:
		var wt := clampf(_elapsed / maxf(0.01, _windup), 0.0, 1.0)
		var rs := lerpf(_world_radius * 0.4, _world_radius, wt)
		_ring.scale = Vector3(rs, rs, 1.0)
		if _mode == Mode.SKY_STRIKE:
			_pillar.position.y = lerpf(9.0, 3.2, wt)
		if _elapsed >= _windup:
			_impact_done = true
			triggered.emit(global_position, _def, _world_radius, _damage_mult)
			_ring.scale = Vector3(_world_radius, _world_radius, 1.0)
			_ring_mat.albedo_color = Color(_def.color.r, _def.color.g, _def.color.b, 0.45)
	else:
		var ft := clampf((_elapsed - _windup) / maxf(0.05, _duration - _windup), 0.0, 1.0)
		_ring_mat.albedo_color.a = 0.45 * (1.0 - ft)
		var rs2 := lerpf(_world_radius, _world_radius * 1.18, ft)
		_ring.scale = Vector3(rs2, rs2, 1.0)
		if _mode == Mode.SKY_STRIKE:
			_pillar_mat.albedo_color.a = 0.56 * (1.0 - ft)
			_pillar.scale = Vector3(_world_radius * lerpf(0.55, 0.85, ft), 1.0 - ft * 0.35, _world_radius * lerpf(0.55, 0.85, ft))

	if _elapsed >= _duration and _pool != null:
		_pool.release(self)


func on_pool_release() -> void:
	_def = null
	_impact_done = false
	_pillar.visible = false
