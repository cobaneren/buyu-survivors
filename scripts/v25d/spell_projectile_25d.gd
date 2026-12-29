class_name SpellProjectile25D
extends Node3D

## Pooled colorful 2.5D spell projectile (uses ALPHA_CUT_DISABLED for soft glow).

signal hit_enemy(enemy: Node3D, def: SpellDefinition, hit_pos: Vector3)

var _pool: Pool3D
var _enemy_pool: Pool3D
var _def: SpellDefinition
var _dir: Vector3 = Vector3.FORWARD
var _life: float = 0.0
var _max_life: float = 2.0
var _pierce_left: int = 1
var _hit_ids: Dictionary = {}

var _core: Sprite3D
var _halo: Sprite3D


func _ready() -> void:
	_halo = Sprite3D.new()
	_halo.texture = SpriteArt25D.get_glow_texture()
	_halo.pixel_size = 0.022
	_halo.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_halo.alpha_cut = SpriteBase3D.ALPHA_CUT_DISABLED
	_halo.shaded = false
	_halo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_halo.render_priority = 1
	add_child(_halo)

	_core = Sprite3D.new()
	_core.texture = SpriteArt25D.get_glow_texture()
	_core.pixel_size = 0.011
	_core.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_core.alpha_cut = SpriteBase3D.ALPHA_CUT_DISABLED
	_core.shaded = false
	_core.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_core.render_priority = 2
	add_child(_core)


func activate(pool: Pool3D, enemy_pool: Pool3D, def: SpellDefinition, start_pos: Vector3, direction: Vector3) -> void:
	_pool = pool
	_enemy_pool = enemy_pool
	_def = def
	_dir = Vector3(direction.x, 0.0, direction.z)
	if _dir.length_squared() < 0.0001:
		_dir = Vector3.FORWARD
	_dir = _dir.normalized()
	global_position = Vector3(start_pos.x, 0.72, start_pos.z)
	_life = 0.0
	_max_life = 1.9
	_pierce_left = def.pierce
	_hit_ids.clear()

	var scale_factor := clampf(def.radius / 0.55, 0.7, 2.1)
	_halo.modulate = Color(def.color.r, def.color.g, def.color.b, 0.35)
	_halo.scale = Vector3.ONE * scale_factor * 1.4
	_core.modulate = def.color.lightened(0.45)
	_core.scale = Vector3.ONE * scale_factor * 0.9


func _process(delta: float) -> void:
	if _def == null:
		return
	global_position += _dir * _def.speed * delta
	_life += delta
	var pulse := 1.0 + sin(_life * 18.0) * 0.08
	_halo.scale = Vector3.ONE * clampf(_def.radius / 0.55, 0.7, 2.1) * 1.4 * pulse

	if _enemy_pool != null:
		var enemies := _enemy_pool.get_active()
		var hit_r_sq := (_def.radius + 0.58) * (_def.radius + 0.58)
		for node in enemies:
			if node == null or not node.visible:
				continue
			var id := node.get_instance_id()
			if _hit_ids.has(id):
				continue
			var dx := node.global_position.x - global_position.x
			var dz := node.global_position.z - global_position.z
			if dx * dx + dz * dz <= hit_r_sq:
				_hit_ids[id] = true
				hit_enemy.emit(node, _def, global_position)
				_pierce_left -= 1
				if _pierce_left <= 0:
					_pool.release(self)
					return

	if _life >= _max_life and _pool != null:
		_pool.release(self)


func on_pool_release() -> void:
	_def = null
	_hit_ids.clear()
