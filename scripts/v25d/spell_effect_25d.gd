class_name SpellEffect25D
extends Node3D

## Pooled 2.5D area spell effect supporting SKY_STRIKE (Fire) and ZONE (Earth).
## Uses QuadMesh ground ring (no Decal) + soft unshaded beam/pillar.

signal triggered(center: Vector3, def: SpellDefinition, damage_mult: float)

enum Mode { SKY_STRIKE, ZONE }

var _pool: Pool3D
var _def: SpellDefinition
var _mode: Mode = Mode.SKY_STRIKE
var _elapsed: float = 0.0
var _windup: float = 0.28
var _duration: float = 0.55
var _impact_done: bool = false
var _damage_mult: float = 1.0

var _ring: MeshInstance3D
var _ring_mat: StandardMaterial3D
var _pillar: MeshInstance3D
var _pillar_mat: StandardMaterial3D


func _ready() -> void:
	_ring = MeshInstance3D.new()
	var quad := QuadMesh.new()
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
	cyl.top_radius = 0.45
	cyl.bottom_radius = 0.85
	cyl.height = 7.0
	cyl.radial_segments = 12
	_pillar.mesh = cyl
	_pillar.position = Vector3(0.0, 3.5, 0.0)
	_pillar.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_pillar_mat = StandardMaterial3D.new()
	_pillar_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_pillar_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_pillar_mat.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	_pillar.material_override = _pillar_mat
	add_child(_pillar)


func activate(pool: Pool3D, mode: Mode, center: Vector3, def: SpellDefinition, damage_mult: float = 1.0) -> void:
	_pool = pool
	_mode = mode
	_def = def
	_damage_mult = damage_mult
	_elapsed = 0.0
	_impact_done = false
	global_position = Vector3(center.x, 0.0, center.z)

	var r := maxf(0.8, def.radius)
	_ring.scale = Vector3(r * 0.65, r * 0.65, 1.0)
	_ring_mat.albedo_color = Color(def.color.r, def.color.g, def.color.b, 0.34)

	if mode == Mode.SKY_STRIKE:
		_windup = 0.24
		_duration = 0.56
		_pillar.visible = true
		_pillar.position = Vector3(0.0, 8.5, 0.0)
		_pillar.scale = Vector3(r * 0.65, 1.0, r * 0.65)
		_pillar_mat.albedo_color = Color(def.color.r, def.color.g, def.color.b, 0.52)
	else:
		_windup = 0.04
		_duration = 0.45
		_pillar.visible = false


func _process(delta: float) -> void:
	if _def == null:
		return
	_elapsed += delta
	var r := maxf(0.8, _def.radius)

	if not _impact_done:
		var wt := clampf(_elapsed / maxf(0.01, _windup), 0.0, 1.0)
		_ring.scale = Vector3(lerpf(r * 0.45, r * 1.15, wt), lerpf(r * 0.45, r * 1.15, wt), 1.0)
		if _mode == Mode.SKY_STRIKE:
			_pillar.position.y = lerpf(9.0, 3.0, wt)
		if _elapsed >= _windup:
			_impact_done = true
			triggered.emit(global_position, _def, _damage_mult)
			_ring.scale = Vector3(r * 1.35, r * 1.35, 1.0)
			_ring_mat.albedo_color = Color(_def.color.r, _def.color.g, _def.color.b, 0.42)
	else:
		var ft := clampf((_elapsed - _windup) / maxf(0.05, _duration - _windup), 0.0, 1.0)
		_ring_mat.albedo_color.a = 0.42 * (1.0 - ft)
		_ring.scale = Vector3(lerpf(r * 1.35, r * 1.65, ft), lerpf(r * 1.35, r * 1.65, ft), 1.0)
		if _mode == Mode.SKY_STRIKE:
			_pillar_mat.albedo_color.a = 0.52 * (1.0 - ft)
			_pillar.scale = Vector3(r * (0.7 + ft * 0.3), 1.0 - ft * 0.35, r * (0.7 + ft * 0.3))

	if _elapsed >= _duration and _pool != null:
		_pool.release(self)


func on_pool_release() -> void:
	_def = null
	_impact_done = false
	_pillar.visible = false
