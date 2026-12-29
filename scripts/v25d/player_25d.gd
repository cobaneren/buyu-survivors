class_name Player25D
extends CharacterBody3D

## Single-hand 2.5D wizard controller (no Dash).
## Supports up to 4 independent auto-casting SpellSlot25D instances simultaneously.

signal health_changed(current: float, max_val: float)
signal died()
signal cast_requested(origin: Vector3, target_pos: Vector3, def: SpellDefinition)
signal slots_changed()

@export var move_speed: float = 6.0
@export var max_hp: float = 100.0
@export var iframe_duration: float = 0.9
@export var hurt_push_radius: float = 3.8
@export var hurt_push_strength: float = 11.0
@export var cast_range: float = 16.0

var hp: float = 100.0
var joystick: FloatingJoystick
var enemy_pool: Pool3D
var slots: Array[SpellSlot25D] = []

var _iframe_timer: float = 0.0
var _wobble_time: float = 0.0
var _dead: bool = false
var _last_facing: Vector3 = Vector3.FORWARD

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


func reset_state(starting_id: StringName, starting_def: SpellDefinition) -> void:
	global_position = Vector3.ZERO
	velocity = Vector3.ZERO
	hp = max_hp
	_iframe_timer = 0.0
	_dead = false
	_last_facing = Vector3.RIGHT
	_sprite.visible = true
	_sprite.modulate = Color.WHITE
	slots.clear()
	if starting_def != null:
		slots.append(SpellSlot25D.new(starting_id, starting_def, 1))
	health_changed.emit(hp, max_hp)
	slots_changed.emit()


func get_slot(element_id: StringName) -> SpellSlot25D:
	for s in slots:
		if s.element_id == element_id:
			return s
	return null


func add_or_upgrade_element(element_id: StringName, def: SpellDefinition) -> int:
	var existing := get_slot(element_id)
	if existing != null:
		existing.upgrade()
		slots_changed.emit()
		return existing.level
	var new_slot := SpellSlot25D.new(element_id, def, 1)
	slots.append(new_slot)
	slots_changed.emit()
	return 1


func _physics_process(delta: float) -> void:
	if _dead:
		return

	var input_2d := _get_move_input()
	var move_dir := Vector3(input_2d.x, 0.0, input_2d.y)
	if move_dir.length_squared() > 0.01:
		_last_facing = move_dir.normalized()

	velocity = move_dir * move_speed
	move_and_slide()
	global_position.y = 0.0
	global_position.x = clampf(global_position.x, -26.0, 26.0)
	global_position.z = clampf(global_position.z, -26.0, 26.0)

	var moving := move_dir.length_squared() > 0.01
	_wobble_time += delta * (11.0 if moving else 3.0)
	_sprite.position.y = 0.92 + (absf(sin(_wobble_time)) * 0.14 if moving else sin(_wobble_time) * 0.03)
	_sprite.rotation.z = sin(_wobble_time) * (0.08 if moving else 0.02)
	if absf(move_dir.x) > 0.08:
		_sprite.flip_h = move_dir.x < 0.0

	if _iframe_timer > 0.0:
		_iframe_timer = maxf(0.0, _iframe_timer - delta)
		_sprite.modulate.a = 0.45 if int(_iframe_timer * 18.0) % 2 == 0 else 1.0
		if _iframe_timer <= 0.0:
			_sprite.modulate = Color.WHITE

	if _iframe_timer <= 0.0 and enemy_pool != null:
		_check_enemy_contact()

	# Independent auto-cast tick for EVERY unlocked spell slot
	if enemy_pool != null and not slots.is_empty():
		_tick_spell_slots(delta)


func _tick_spell_slots(delta: float) -> void:
	for slot in slots:
		if slot.cooldown_left > 0.0:
			slot.cooldown_left = maxf(0.0, slot.cooldown_left - delta)
		if slot.cooldown_left > 0.0:
			continue

		var def := slot.definition
		var target_pos := Vector3.ZERO
		var has_target := false

		if def.delivery_type == SpellDefinition.DeliveryType.SKY_STRIKE:
			var best := _find_cluster_center()
			if best != null:
				target_pos = best.global_position
				has_target = true
		elif def.delivery_type == SpellDefinition.DeliveryType.ZONE:
			# Earth tremor erupts right around player if enemies are close, else at nearest cluster
			if _has_enemy_within(def.radius * 2.2):
				target_pos = global_position
				has_target = true
			else:
				var near_e := _find_nearest_enemy()
				if near_e != null:
					target_pos = near_e.global_position
					has_target = true
		else:
			var nearest := _find_nearest_enemy()
			if nearest != null:
				target_pos = nearest.global_position
				has_target = true

		if has_target:
			cast_requested.emit(global_position, target_pos, def)
			slot.cooldown_left = def.cooldown


func _get_move_input() -> Vector2:
	if joystick != null and joystick.is_active and joystick.direction.length_squared() > 0.001:
		return joystick.direction
	return Input.get_vector("move_left", "move_right", "move_up", "move_down")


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


func _has_enemy_within(radius: float) -> bool:
	var r_sq := radius * radius
	for node in enemy_pool.get_active():
		var enemy := node as Enemy25D
		if enemy == null or not enemy.is_alive():
			continue
		var dx := enemy.global_position.x - global_position.x
		var dz := enemy.global_position.z - global_position.z
		if dx * dx + dz * dz <= r_sq:
			return true
	return false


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


func _find_cluster_center() -> Enemy25D:
	var best: Enemy25D = null
	var best_score: float = -1.0
	var max_sq := cast_range * cast_range
	var active := enemy_pool.get_active()
	for node in active:
		var candidate := node as Enemy25D
		if candidate == null or not candidate.is_alive():
			continue
		var pdx := candidate.global_position.x - global_position.x
		var pdz := candidate.global_position.z - global_position.z
		var pdist_sq := pdx * pdx + pdz * pdz
		if pdist_sq > max_sq:
			continue
		var neighbors := 0
		for other_node in active:
			var other := other_node as Enemy25D
			if other == null or not other.is_alive():
				continue
			var dx := other.global_position.x - candidate.global_position.x
			var dz := other.global_position.z - candidate.global_position.z
			if dx * dx + dz * dz <= 3.2 * 3.2:
				neighbors += 1
		var score := float(neighbors) - sqrt(pdist_sq) * 0.08
		if score > best_score:
			best_score = score
			best = candidate
	return best
