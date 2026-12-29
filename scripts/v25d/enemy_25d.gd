class_name Enemy25D
extends CharacterBody3D

## Grotesque dark enemy (Cult of the Lamb aesthetic) with:
## - ALPHA_CUT_DISCARD Sprite3D (opaque body, fast mobile rendering)
## - QuadMesh blob shadow (no Decal)
## - Per-enemy reaction_cooldown (0.45s) for AlchemySystem
## - Knockback, slow CC, and brief white hit flash

signal died(enemy: Enemy25D, pos: Vector3)

@export var base_speed: float = 2.65
@export var max_hp: float = 34.0
@export var contact_damage: float = 12.0
@export var radius: float = 0.52

var hp: float = 34.0
var element_tag: StringName = &""
var element_tag_timer: float = 0.0
var reaction_cooldown: float = 0.0

var _pool: Pool3D
var _target: Node3D
var _knockback_vel: Vector3 = Vector3.ZERO
var _slow_factor: float = 0.0
var _slow_timer: float = 0.0
var _hit_flash_timer: float = 0.0
var _wobble_time: float = 0.0
var _alive: bool = false

var _sprite: Sprite3D
var _shadow: MeshInstance3D


func _ready() -> void:
	collision_layer = 2 # enemy
	collision_mask = 1  # player

	var col := CollisionShape3D.new()
	var shape := CapsuleShape3D.new()
	shape.radius = radius
	shape.height = 1.1
	col.shape = shape
	col.position = Vector3(0.0, 0.55, 0.0)
	add_child(col)

	_shadow = MeshInstance3D.new()
	var quad := QuadMesh.new()
	quad.size = Vector2(1.25, 0.95)
	_shadow.mesh = quad
	_shadow.rotation_degrees = Vector3(-90.0, 0.0, 0.0)
	_shadow.position = Vector3(0.0, 0.02, 0.0)
	_shadow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var smat := StandardMaterial3D.new()
	smat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	smat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	smat.albedo_texture = SpriteArt25D.get_shadow_texture()
	smat.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	_shadow.material_override = smat
	add_child(_shadow)

	_sprite = Sprite3D.new()
	_sprite.texture = SpriteArt25D.get_enemy_texture()
	_sprite.pixel_size = 0.014
	_sprite.billboard = BaseMaterial3D.BILLBOARD_FIXED_Y
	_sprite.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	_sprite.shaded = false
	_sprite.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_sprite.position = Vector3(0.0, 0.88, 0.0)
	add_child(_sprite)


func spawn(pool: Pool3D, target: Node3D, pos: Vector3, hp_mult: float = 1.0, speed_mult: float = 1.0) -> void:
	_pool = pool
	_target = target
	global_position = Vector3(pos.x, 0.0, pos.z)
	max_hp = 34.0 * hp_mult
	hp = max_hp
	base_speed = 2.65 * speed_mult
	element_tag = &""
	element_tag_timer = 0.0
	reaction_cooldown = 0.0
	_knockback_vel = Vector3.ZERO
	_slow_factor = 0.0
	_slow_timer = 0.0
	_hit_flash_timer = 0.0
	_wobble_time = randf() * TAU
	_alive = true
	_sprite.modulate = Color.WHITE


func _physics_process(delta: float) -> void:
	if not _alive or _target == null:
		return

	if reaction_cooldown > 0.0:
		reaction_cooldown = maxf(0.0, reaction_cooldown - delta)
	if element_tag_timer > 0.0:
		element_tag_timer -= delta
		if element_tag_timer <= 0.0:
			element_tag = &""
	if _slow_timer > 0.0:
		_slow_timer -= delta
		if _slow_timer <= 0.0:
			_slow_factor = 0.0
	if _hit_flash_timer > 0.0:
		_hit_flash_timer -= delta
		if _hit_flash_timer <= 0.0:
			_sprite.modulate = _get_status_tint()

	var to_target := Vector3(_target.global_position.x - global_position.x, 0.0, _target.global_position.z - global_position.z)
	var dist := to_target.length()
	var dir := to_target / dist if dist > 0.001 else Vector3.ZERO

	var move_speed := base_speed * (1.0 - _slow_factor)
	velocity = dir * move_speed + _knockback_vel
	_knockback_vel = _knockback_vel.move_toward(Vector3.ZERO, 22.0 * delta)
	move_and_slide()
	global_position.y = 0.0

	# Subtle grotesque waddle
	_wobble_time += delta * (7.5 if move_speed > 0.5 else 2.0)
	_sprite.position.y = 0.88 + absf(sin(_wobble_time)) * 0.09
	_sprite.rotation.z = sin(_wobble_time) * 0.06
	if absf(dir.x) > 0.08:
		_sprite.flip_h = dir.x < 0.0


func apply_hit(amount: float, push_dir: Vector3, knockback_force: float, slow: float, slow_duration: float, tag: StringName = &"") -> void:
	if not _alive:
		return
	hp -= amount
	var pdir := Vector3(push_dir.x, 0.0, push_dir.z)
	if pdir.length_squared() > 0.0001:
		_knockback_vel += pdir.normalized() * knockback_force
	if slow > 0.0 and slow_duration > 0.0:
		_slow_factor = maxf(_slow_factor, clampf(slow, 0.0, 0.88))
		_slow_timer = maxf(_slow_timer, slow_duration)
	if tag != &"":
		element_tag = tag
		element_tag_timer = 4.0

	_hit_flash_timer = 0.09
	_sprite.modulate = Color(2.2, 2.2, 2.2, 1.0)

	if hp <= 0.0:
		_alive = false
		died.emit(self, global_position)
		if _pool != null:
			_pool.release(self)


func apply_pushback(origin: Vector3, strength: float) -> void:
	var away := Vector3(global_position.x - origin.x, 0.0, global_position.z - origin.z)
	if away.length_squared() < 0.0001:
		away = Vector3.RIGHT.rotated(Vector3.UP, randf() * TAU)
	_knockback_vel += away.normalized() * strength


func trigger_reaction_cooldown() -> void:
	reaction_cooldown = AlchemySystem.REACTION_COOLDOWN
	element_tag = &""
	element_tag_timer = 0.0


func is_alive() -> bool:
	return _alive


func _get_status_tint() -> Color:
	if _slow_factor >= 0.65:
		return Color(0.55, 0.92, 1.0, 1.0)
	match element_tag:
		&"fire":
			return Color(1.0, 0.68, 0.52, 1.0)
		&"water":
			return Color(0.62, 0.88, 1.0, 1.0)
		&"earth":
			return Color(1.0, 0.88, 0.55, 1.0)
		&"wind":
			return Color(0.62, 1.0, 0.78, 1.0)
	if _slow_factor > 0.05:
		return Color(0.86, 0.88, 1.0, 1.0)
	return Color.WHITE


func on_pool_release() -> void:
	_alive = false
	_knockback_vel = Vector3.ZERO
	_slow_factor = 0.0
	_slow_timer = 0.0
	element_tag = &""
	element_tag_timer = 0.0
	reaction_cooldown = 0.0
