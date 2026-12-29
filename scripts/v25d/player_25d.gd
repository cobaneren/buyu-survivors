class_name Player25D
extends CharacterBody3D

## Single-hand 2.5D wizard controller (no Dash).
## Survival relies on movement speed, positioning, CC spells, I-Frames, and hurt pushback pulse.

signal health_changed(current: float, max_val: float)
signal died()
signal cast_requested(origin: Vector3, target_pos: Vector3, def: SpellDefinition)

@export var move_speed: float = 5.9
@export var max_hp: float = 100.0
@export var iframe_duration: float = 0.9
@export var hurt_push_radius: float = 3.6
@export var hurt_push_strength: float = 10.5
@export var cast_range: float = 15.0

var hp: float = 100.0
var joystick: FloatingJoystick
var enemy_pool: Pool3D
var current_spell: SpellDefinition

var _iframe_timer: float = 0.0
var _cast_timer: float = 0.25
var _wobble_time: float = 0.0
var _dead: bool = false

var _sprite: Sprite3D
var _shadow: MeshInstance3D


func _ready() -> void:
	collision_layer = 1 # player
	collision_mask = 2  # enemy

	var col := CollisionShape3D.new()
	var shape := CapsuleShape3D.new()
	shape.radius = 0.42
	shape.height = 1.0
	col.shape = shape
	col.position = Vector3(0.0, 0.5, 0.0)
	add_child(col)

	# QuadMesh blob shadow (no Decal)
	_shadow = MeshInstance3D.new()
	var quad := QuadMesh.new()
	quad.size = Vector2(1.35, 1.0)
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

	# Cute small wizard with oversized hat (ALPHA_CUT_DISCARD)
	_sprite = Sprite3D.new()
	_sprite.texture = SpriteArt25D.get_wizard_texture()
	_sprite.pixel_size = 0.0155
	_sprite.billboard = BaseMaterial3D.BILLBOARD_FIXED_Y
	_sprite.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	_sprite.shaded = false
	_sprite.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_sprite.position = Vector3(0.0, 0.92, 0.0)
	add_child(_sprite)

	hp = max_hp


func reset_state() -> void:
	global_position = Vector3.ZERO
	velocity = Vector3.ZERO
	hp = max_hp
	_iframe_timer = 0.0
	_cast_timer = 0.2
	_dead = false
	_sprite.visible = true
	_sprite.modulate = Color.WHITE
	health_changed.emit(hp, max_hp)


func _physics_process(delta: float) -> void:
	if _dead:
		return

	var input_2d := _get_move_input()
	var move_dir := Vector3(input_2d.x, 0.0, input_2d.y)
	velocity = move_dir * move_speed
	move_and_slide()
	global_position.y = 0.0
	# Soft arena bounds
	global_position.x = clampf(global_position.x, -26.0, 26.0)
	global_position.z = clampf(global_position.z, -26.0, 26.0)

	# Cute bounce animation while moving
	var moving := move_dir.length_squared() > 0.01
	_wobble_time += delta * (11.0 if moving else 3.0)
	_sprite.position.y = 0.92 + (absf(sin(_wobble_time)) * 0.14 if moving else sin(_wobble_time) * 0.03)
	_sprite.rotation.z = sin(_wobble_time) * (0.08 if moving else 0.02)
	if absf(move_dir.x) > 0.08:
		_sprite.flip_h = move_dir.x < 0.0

	# I-Frame timer & blink
	if _iframe_timer > 0.0:
		_iframe_timer = maxf(0.0, _iframe_timer - delta)
		_sprite.modulate.a = 0.45 if int(_iframe_timer * 18.0) % 2 == 0 else 1.0
		if _iframe_timer <= 0.0:
			_sprite.modulate = Color.WHITE

	# Contact damage check against enemy pool
	if _iframe_timer <= 0.0 and enemy_pool != null:
		_check_enemy_contact()

	# Auto-cast nearest enemy
	if current_spell != null and enemy_pool != null:
		_cast_timer -= delta
		if _cast_timer <= 0.0:
			var target := _find_nearest_enemy()
			if target != null:
				cast_requested.emit(global_position, target.global_position, current_spell)
				_cast_timer = current_spell.cooldown


func _get_move_input() -> Vector2:
	if joystick != null and joystick.is_active and joystick.direction.length_squared() > 0.001:
		return joystick.direction
	var kb := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	return kb


func _check_enemy_contact() -> void:
	var enemies := enemy_pool.get_active()
	for node in enemies:
		var enemy := node as Enemy25D
		if enemy == null or not enemy.is_alive():
			continue
		var dx := enemy.global_position.x - global_position.x
		var dz := enemy.global_position.z - global_position.z
		var hit_dist := enemy.radius + 0.46
		if dx * dx + dz * dz <= hit_dist * hit_dist:
			take_damage(enemy.contact_damage)
			return


func take_damage(amount: float) -> void:
	if _dead or _iframe_timer > 0.0:
		return
	hp = maxf(0.0, hp - amount)
	_iframe_timer = iframe_duration
	health_changed.emit(hp, max_hp)
	_trigger_hurt_pushback()
	if hp <= 0.0:
		_dead = true
		died.emit()


func _trigger_hurt_pushback() -> void:
	if enemy_pool == null:
		return
	var r_sq := hurt_push_radius * hurt_push_radius
	for node in enemy_pool.get_active():
		var enemy := node as Enemy25D
		if enemy == null or not enemy.is_alive():
			continue
		var dx := enemy.global_position.x - global_position.x
		var dz := enemy.global_position.z - global_position.z
		if dx * dx + dz * dz <= r_sq:
			enemy.apply_pushback(global_position, hurt_push_strength)


func _find_nearest_enemy() -> Enemy25D:
	var nearest: Enemy25D = null
	var best_sq := cast_range * cast_range
	for node in enemy_pool.get_active():
		var enemy := node as Enemy25D
		if enemy == null or not enemy.is_alive():
			continue
		var dx := enemy.global_position.x - global_position.x
		var dz := enemy.global_position.z - global_position.z
		var d_sq := dx * dx + dz * dz
		if d_sq < best_sq:
			best_sq = d_sq
			nearest = enemy
	return nearest
