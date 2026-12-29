extends Node3D

## Vertical slice orchestrator for the 2.5D Android-first Büyü Survivors game.

@onready var _camera: Camera3D = $Camera3D
@onready var _floor: MeshInstance3D = $ArenaFloor
@onready var _player: Player25D = $Player25D
@onready var _enemy_pool: Pool3D = $Pools/EnemyPool
@onready var _projectile_pool: Pool3D = $Pools/ProjectilePool
@onready var _ground_mark_pool: Pool3D = $Pools/GroundMarkPool
@onready var _xp_pool: Pool3D = $Pools/XpPool
@onready var _effect_pool: Pool3D = $Pools/EffectPool
@onready var _damage_number_pool: Pool3D = $Pools/DamageNumberPool
@onready var _hud_layer: CanvasLayer = $HUDLayer
@onready var _joystick: FloatingJoystick = $HUDLayer/FloatingJoystick

var _elements: Dictionary = {}
var _element_levels: Dictionary = {}
var _current_element_id: StringName = &"water"

var _spawn_timer: float = 0.7
var _elapsed: float = 0.0
var _kills: int = 0
var _xp: int = 0
var _xp_to_next: int = 6
var _level: int = 1
var _game_over: bool = false
var _level_up_open: bool = false

# Camera follow settings (-50° pitch, narrow FOV 30°)
var _cam_offset: Vector3 = Vector3(0.0, 19.5, 16.35)

# HUD refs
var _hud_margin: MarginContainer
var _hp_bar: ProgressBar
var _hp_label: Label
var _xp_bar: ProgressBar
var _xp_label: Label
var _stats_label: Label
var _reaction_label: Label
var _reaction_timer: float = 0.0
var _element_buttons: Dictionary = {}
var _level_up_modal: LevelUp25D
var _pause_panel: PanelContainer
var _gameover_panel: PanelContainer
var _gameover_summary: Label


func _ready() -> void:
	_reset_elements()
	_setup_environment()
	_setup_floor()
	_setup_pools()
	_setup_hud()

	_player.joystick = _joystick
	_player.enemy_pool = _enemy_pool
	_player.current_spell = _elements[_current_element_id]
	_player.health_changed.connect(_on_player_health_changed)
	_player.died.connect(_on_player_died)
	_player.cast_requested.connect(_on_player_cast_requested)

	_camera.fov = 30.0
	_camera.rotation_degrees = Vector3(-50.0, 0.0, 0.0)
	_camera.global_position = _player.global_position + _cam_offset

	_start_run()


func _reset_elements() -> void:
	_elements = SpellDefinition.create_default_elements()
	_element_levels = {
		&"fire": 1,
		&"water": 1,
		&"earth": 1,
		&"wind": 1,
	}


func _setup_environment() -> void:
	var we := $WorldEnvironment as WorldEnvironment
	if we != null and we.environment == null:
		var env := Environment.new()
		env.background_mode = Environment.BG_COLOR
		env.background_color = Color(0.055, 0.06, 0.08, 1.0)
		env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
		env.ambient_light_color = Color(0.75, 0.78, 0.9, 1.0)
		env.ambient_light_energy = 0.55
		env.tonemap_mode = Environment.TONE_MAPPER_AGX
		we.environment = env

	var sun := $DirectionalLight3D as DirectionalLight3D
	if sun != null:
		sun.rotation_degrees = Vector3(-58.0, -35.0, 0.0)
		sun.light_energy = 1.05
		sun.shadow_enabled = false


func _setup_floor() -> void:
	var mat := StandardMaterial3D.new()
	mat.albedo_texture = SpriteArt25D.get_floor_texture()
	mat.uv1_scale = Vector3(14.0, 14.0, 1.0)
	mat.roughness = 0.95
	mat.specular_mode = BaseMaterial3D.SPECULAR_DISABLED
	_floor.material_override = mat


func _setup_pools() -> void:
	_enemy_pool.configure(func() -> Node3D:
		var e := Enemy25D.new()
		e.died.connect(_on_enemy_died)
		return e
	, 48)

	_projectile_pool.configure(func() -> Node3D:
		var p := SpellProjectile25D.new()
		p.hit_enemy.connect(_on_projectile_hit_enemy)
		return p
	, 48)

	_ground_mark_pool.configure(func() -> Node3D:
		return GroundMark25D.new()
	, 36)

	_xp_pool.configure(func() -> Node3D:
		var gem := XpGem25D.new()
		gem.collected.connect(_on_xp_collected)
		return gem
	, 48)

	_effect_pool.configure(func() -> Node3D:
		var fx := SpellEffect25D.new()
		fx.triggered.connect(_on_area_effect_triggered)
		return fx
	, 16)

	_damage_number_pool.configure(func() -> Node3D:
		return DamageNumber25D.new()
	, 32)


func _setup_hud() -> void:
	_hud_margin = MarginContainer.new()
	_hud_margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_hud_margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hud_layer.add_child(_hud_margin)
	_apply_safe_area_margins()

	var root_vbox := VBoxContainer.new()
	root_vbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	root_vbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_hud_margin.add_child(root_vbox)

	# Top bar
	var top_hbox := HBoxContainer.new()
	top_hbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top_hbox.add_theme_constant_override("separation", 12)
	root_vbox.add_child(top_hbox)

	var bars_box := VBoxContainer.new()
	bars_box.custom_minimum_size = Vector2(230, 0)
	bars_box.add_theme_constant_override("separation", 4)
	bars_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top_hbox.add_child(bars_box)

	_hp_bar = _create_bar(Color(0.92, 0.25, 0.36, 1.0), 20.0)
	bars_box.add_child(_hp_bar)
	_hp_label = Label.new()
	_hp_label.text = "Can: 100 / 100"
	_hp_label.add_theme_font_size_override("font_size", 13)
	bars_box.add_child(_hp_label)

	_xp_bar = _create_bar(Color(0.28, 0.88, 0.56, 1.0), 12.0)
	_xp_bar.max_value = _xp_to_next
	_xp_bar.value = 0
	bars_box.add_child(_xp_bar)
	_xp_label = Label.new()
	_xp_label.text = "Sv. 1  •  XP: 0 / 6"
	_xp_label.add_theme_font_size_override("font_size", 12)
	bars_box.add_child(_xp_label)

	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top_hbox.add_child(spacer)

	_stats_label = Label.new()
	_stats_label.text = "00:00  |  Leş: 0  |  60 FPS"
	_stats_label.add_theme_font_size_override("font_size", 16)
	top_hbox.add_child(_stats_label)

	var pause_btn := Button.new()
	pause_btn.text = "II"
	pause_btn.custom_minimum_size = Vector2(56, 48)
	pause_btn.focus_mode = Control.FOCUS_NONE
	pause_btn.pressed.connect(_toggle_pause)
	top_hbox.add_child(pause_btn)

	# Reaction toast
	_reaction_label = Label.new()
	_reaction_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_reaction_label.add_theme_font_size_override("font_size", 22)
	_reaction_label.modulate.a = 0.0
	_reaction_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root_vbox.add_child(_reaction_label)

	var mid_spacer := Control.new()
	mid_spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	mid_spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root_vbox.add_child(mid_spacer)

	# Bottom element selector bar
	var elem_bar := HBoxContainer.new()
	elem_bar.alignment = BoxContainer.ALIGNMENT_CENTER
	elem_bar.add_theme_constant_override("separation", 10)
	elem_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root_vbox.add_child(elem_bar)

	for id in [&"fire", &"water", &"earth", &"wind"]:
		var btn := Button.new()
		btn.custom_minimum_size = Vector2(114, 52)
		btn.focus_mode = Control.FOCUS_NONE
		btn.pressed.connect(_select_element.bind(id))
		_element_buttons[id] = btn
		elem_bar.add_child(btn)
	_refresh_element_buttons()

	_level_up_modal = LevelUp25D.new()
	_level_up_modal.element_picked.connect(_on_level_up_element_picked)
	_hud_layer.add_child(_level_up_modal)

	_pause_panel = _build_overlay_panel("Duraklatıldı", "Devam Et", _toggle_pause, "Yeniden Başlat", _start_run)
	_gameover_panel = _build_overlay_panel("Yenildin", "Yeniden Başlat", _start_run, "", Callable())
	_gameover_summary = _gameover_panel.get_node("VBox/Summary") as Label


func _create_bar(fill_color: Color, height: float) -> ProgressBar:
	var bar := ProgressBar.new()
	bar.max_value = 100.0
	bar.value = 100.0
	bar.show_percentage = false
	bar.custom_minimum_size = Vector2(230, height)
	var fill := StyleBoxFlat.new()
	fill.bg_color = fill_color
	fill.set_corner_radius_all(5)
	var bg := StyleBoxFlat.new()
	bg.bg_color = Color(0.08, 0.08, 0.12, 0.85)
	bg.set_corner_radius_all(5)
	bar.add_theme_stylebox_override("fill", fill)
	bar.add_theme_stylebox_override("background", bg)
	return bar


func _build_overlay_panel(title: String, primary_text: String, primary_cb: Callable, secondary_text: String, secondary_cb: Callable) -> PanelContainer:
	var panel := PanelContainer.new()
	panel.visible = false
	panel.process_mode = Node.PROCESS_MODE_ALWAYS
	panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	panel.custom_minimum_size = Vector2(320, 200)
	panel.grow_horizontal = Control.GROW_DIRECTION_BOTH
	panel.grow_vertical = Control.GROW_DIRECTION_BOTH

	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.08, 0.08, 0.12, 0.94)
	style.border_color = Color(0.45, 0.38, 0.72, 0.9)
	style.set_border_width_all(2)
	style.set_corner_radius_all(12)
	style.set_content_margin_all(20)
	panel.add_theme_stylebox_override("panel", style)

	var vbox := VBoxContainer.new()
	vbox.name = "VBox"
	vbox.add_theme_constant_override("separation", 12)
	panel.add_child(vbox)

	var title_lbl := Label.new()
	title_lbl.text = title
	title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title_lbl.add_theme_font_size_override("font_size", 26)
	vbox.add_child(title_lbl)

	var summary := Label.new()
	summary.name = "Summary"
	summary.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	summary.text = ""
	vbox.add_child(summary)

	var b1 := Button.new()
	b1.text = primary_text
	b1.custom_minimum_size = Vector2(0, 50)
	b1.focus_mode = Control.FOCUS_NONE
	b1.pressed.connect(primary_cb)
	vbox.add_child(b1)

	if secondary_text != "" and secondary_cb.is_valid():
		var b2 := Button.new()
		b2.text = secondary_text
		b2.custom_minimum_size = Vector2(0, 46)
		b2.focus_mode = Control.FOCUS_NONE
		b2.pressed.connect(secondary_cb)
		vbox.add_child(b2)

	_hud_layer.add_child(panel)
	return panel


func _apply_safe_area_margins() -> void:
	var pad_left := 18
	var pad_right := 18
	var pad_top := 14
	var pad_bottom := 16
	if OS.has_feature("android") or OS.has_feature("ios"):
		var safe := DisplayServer.get_display_safe_area()
		var win := DisplayServer.window_get_size()
		if win.x > 0 and win.y > 0 and safe.size.x > 0:
			var vp_size := get_viewport().get_visible_rect().size
			var sx := vp_size.x / float(win.x)
			var sy := vp_size.y / float(win.y)
			pad_left = maxi(pad_left, int(safe.position.x * sx) + 8)
			pad_top = maxi(pad_top, int(safe.position.y * sy) + 8)
			pad_right = maxi(pad_right, int((win.x - safe.end.x) * sx) + 8)
			pad_bottom = maxi(pad_bottom, int((win.y - safe.end.y) * sy) + 8)
	_hud_margin.add_theme_constant_override("margin_left", pad_left)
	_hud_margin.add_theme_constant_override("margin_right", pad_right)
	_hud_margin.add_theme_constant_override("margin_top", pad_top)
	_hud_margin.add_theme_constant_override("margin_bottom", pad_bottom)


func _select_element(id: StringName) -> void:
	_current_element_id = id
	_player.current_spell = _elements[id]
	_refresh_element_buttons()


func _refresh_element_buttons() -> void:
	for id in _element_buttons.keys():
		var btn := _element_buttons[id] as Button
		var def := _elements[id] as SpellDefinition
		var lv: int = int(_element_levels.get(id, 1))
		btn.text = "%s (Sv.%d)" % [def.display_name, lv]
		var style := StyleBoxFlat.new()
		style.set_corner_radius_all(8)
		style.set_border_width_all(3 if id == _current_element_id else 1)
		style.border_color = def.color if id == _current_element_id else def.color.darkened(0.45)
		style.bg_color = def.color.darkened(0.55) if id == _current_element_id else Color(0.1, 0.1, 0.14, 0.85)
		btn.add_theme_stylebox_override("normal", style)
		btn.add_theme_stylebox_override("hover", style)
		btn.add_theme_stylebox_override("pressed", style)


func _start_run() -> void:
	get_tree().paused = false
	_reset_elements()
	_current_element_id = &"water"
	_player.current_spell = _elements[_current_element_id]
	_game_over = false
	_level_up_open = false
	_elapsed = 0.0
	_kills = 0
	_xp = 0
	_level = 1
	_xp_to_next = 6
	_spawn_timer = 0.5
	_pause_panel.visible = false
	_gameover_panel.visible = false
	_level_up_modal.visible = false
	_joystick.reset()
	_enemy_pool.release_all()
	_projectile_pool.release_all()
	_ground_mark_pool.release_all()
	_xp_pool.release_all()
	_effect_pool.release_all()
	_damage_number_pool.release_all()
	_player.reset_state()
	_camera.global_position = _player.global_position + _cam_offset
	_refresh_xp_ui()
	_refresh_element_buttons()
	for _i in range(5):
		_spawn_enemy()


func _refresh_xp_ui() -> void:
	_xp_bar.max_value = _xp_to_next
	_xp_bar.value = _xp
	_xp_label.text = "Sv. %d  •  XP: %d / %d" % [_level, _xp, _xp_to_next]


func _process(delta: float) -> void:
	if _reaction_timer > 0.0:
		_reaction_timer -= delta
		_reaction_label.modulate.a = clampf(_reaction_timer * 1.4, 0.0, 1.0)

	if get_tree().paused or _game_over:
		return

	_elapsed += delta
	_spawn_timer -= delta
	if _spawn_timer <= 0.0:
		_spawn_enemy()
		var rate := maxf(0.24, 1.02 - _elapsed * 0.012)
		_spawn_timer = rate

	var desired_cam := _player.global_position + _cam_offset
	_camera.global_position = _camera.global_position.lerp(desired_cam, clampf(delta * 7.5, 0.0, 1.0))

	var mins := int(_elapsed) / 60
	var secs := int(_elapsed) % 60
	_stats_label.text = "%02d:%02d  |  Leş: %d  |  %d FPS" % [mins, secs, _kills, Engine.get_frames_per_second()]


func _spawn_enemy() -> void:
	if _enemy_pool.get_active().size() >= 70:
		return
	var enemy := _enemy_pool.acquire() as Enemy25D
	if enemy == null:
		return
	var angle := randf() * TAU
	var dist := randf_range(11.5, 14.5)
	var pos := _player.global_position + Vector3(cos(angle) * dist, 0.0, sin(angle) * dist)
	pos.x = clampf(pos.x, -25.0, 25.0)
	pos.z = clampf(pos.z, -25.0, 25.0)
	var hp_mult := 1.0 + _elapsed * 0.016
	var spd_mult := clampf(1.0 + _elapsed * 0.004, 1.0, 1.45)
	enemy.spawn(_enemy_pool, _player, pos, hp_mult, spd_mult)


func _on_player_cast_requested(origin: Vector3, target_pos: Vector3, def: SpellDefinition) -> void:
	if def.delivery_type == SpellDefinition.DeliveryType.SKY_STRIKE:
		var fx := _effect_pool.acquire() as SpellEffect25D
		if fx != null:
			fx.activate(_effect_pool, SpellEffect25D.Mode.SKY_STRIKE, target_pos, def, 1.15)
		return
	if def.delivery_type == SpellDefinition.DeliveryType.ZONE:
		var fx := _effect_pool.acquire() as SpellEffect25D
		if fx != null:
			fx.activate(_effect_pool, SpellEffect25D.Mode.ZONE, target_pos, def, 1.0)
		return

	var dir := Vector3(target_pos.x - origin.x, 0.0, target_pos.z - origin.z)
	if dir.length_squared() < 0.0001:
		dir = Vector3.FORWARD
	dir = dir.normalized()

	var count := maxi(1, def.projectile_count)
	for i in range(count):
		var p := _projectile_pool.acquire() as SpellProjectile25D
		if p == null:
			continue
		var angle_offset := 0.0
		if count > 1:
			angle_offset = deg_to_rad(def.spread_deg * (float(i) - float(count - 1) * 0.5))
		var shot_dir := dir.rotated(Vector3.UP, angle_offset)
		p.activate(_projectile_pool, _enemy_pool, def, origin, shot_dir)

	var mark := _ground_mark_pool.acquire() as GroundMark25D
	if mark != null:
		mark.activate(_ground_mark_pool, origin, def.color, 0.65, 0.24, 0.26, 1.45)


func _on_area_effect_triggered(center: Vector3, def: SpellDefinition, damage_mult: float) -> void:
	var r := maxf(1.2, def.radius * 1.45)
	var r_sq := r * r
	var dmg := def.damage * damage_mult

	var mark := _ground_mark_pool.acquire() as GroundMark25D
	if mark != null:
		mark.activate(_ground_mark_pool, center, def.color, r * 0.9, 0.52, 0.34, 1.35)

	for node in _enemy_pool.get_active().duplicate():
		var e := node as Enemy25D
		if e == null or not e.is_alive():
			continue
		var dx := e.global_position.x - center.x
		var dz := e.global_position.z - center.z
		if dx * dx + dz * dz <= r_sq:
			_apply_spell_hit(e, def, dmg, Vector3(dx, 0.0, dz), center)


func _on_projectile_hit_enemy(enemy_node: Node3D, def: SpellDefinition, hit_pos: Vector3) -> void:
	var enemy := enemy_node as Enemy25D
	if enemy == null or not enemy.is_alive():
		return
	var push_dir := Vector3(enemy.global_position.x - _player.global_position.x, 0.0, enemy.global_position.z - _player.global_position.z)
	_apply_spell_hit(enemy, def, def.damage, push_dir, hit_pos)

	var mark := _ground_mark_pool.acquire() as GroundMark25D
	if mark != null:
		mark.activate(_ground_mark_pool, enemy.global_position, def.color, def.radius * 0.85, 0.34, 0.3, 1.4)


func _apply_spell_hit(enemy: Enemy25D, def: SpellDefinition, dmg: float, push_dir: Vector3, impact_pos: Vector3) -> void:
	var reaction := AlchemySystem.try_react(enemy.element_tag, def.element_id, enemy.reaction_cooldown)
	if not reaction.is_empty():
		enemy.trigger_reaction_cooldown()
		_trigger_reaction_aoe(impact_pos, dmg, reaction)
	else:
		enemy.apply_hit(dmg, push_dir, def.knockback, def.cc_slow, def.cc_duration, def.element_id)
		_spawn_damage_number(enemy.global_position, str(int(round(dmg))), def.color.lightened(0.25), false)


func _trigger_reaction_aoe(center: Vector3, base_damage: float, reaction: Dictionary) -> void:
	var radius: float = reaction.get("radius", 2.2)
	var r_sq := radius * radius
	var dmg: float = base_damage * reaction.get("damage_mult", 1.35)
	var col: Color = reaction.get("color", Color.WHITE)
	var knock: float = reaction.get("knockback", 5.0)
	var slow: float = reaction.get("slow", 0.35)
	var slow_dur: float = reaction.get("slow_duration", 1.5)
	var rname := String(reaction.get("name", "Tepkime!"))

	var mark := _ground_mark_pool.acquire() as GroundMark25D
	if mark != null:
		mark.activate(_ground_mark_pool, center, col, radius * 0.95, 0.55, 0.35, 1.35)

	for node in _enemy_pool.get_active().duplicate():
		var e := node as Enemy25D
		if e == null or not e.is_alive():
			continue
		var dx := e.global_position.x - center.x
		var dz := e.global_position.z - center.z
		if dx * dx + dz * dz <= r_sq:
			e.apply_hit(dmg, Vector3(dx, 0.0, dz), knock, slow, slow_dur, &"")

	_spawn_damage_number(center, rname, col, true)
	_reaction_label.text = rname
	_reaction_label.modulate = col
	_reaction_timer = 1.0


func _spawn_damage_number(pos: Vector3, text: String, color: Color, is_reaction: bool) -> void:
	var dn := _damage_number_pool.acquire() as DamageNumber25D
	if dn != null:
		dn.popup(_damage_number_pool, pos, text, color, is_reaction)


func _on_enemy_died(_enemy: Enemy25D, pos: Vector3) -> void:
	_kills += 1
	var mark := _ground_mark_pool.acquire() as GroundMark25D
	if mark != null:
		mark.activate(_ground_mark_pool, pos, Color(0.85, 0.8, 0.95, 1.0), 0.72, 0.3, 0.28, 1.55)
	var gem := _xp_pool.acquire() as XpGem25D
	if gem != null:
		var val := 3 if (_kills % 10 == 0) else 1
		gem.spawn(_xp_pool, _player, pos, val)


func _on_xp_collected(value: int) -> void:
	if _game_over:
		return
	_xp += value
	if _xp >= _xp_to_next:
		_xp -= _xp_to_next
		_level += 1
		_xp_to_next = int(round(_xp_to_next * 1.35 + 2.0))
		_open_level_up()
	_refresh_xp_ui()


func _open_level_up() -> void:
	_level_up_open = true
	_joystick.reset()
	get_tree().paused = true
	_level_up_modal.open_for_level(_level, _elements, _element_levels)


func _on_level_up_element_picked(id: StringName) -> void:
	var def := _elements[id] as SpellDefinition
	var next_lv: int = int(_element_levels.get(id, 1)) + 1
	_element_levels[id] = next_lv

	def.damage += 4.5
	def.radius = minf(2.4, def.radius + 0.14)
	def.cooldown = maxf(0.24, def.cooldown * 0.92)
	if id == &"water" and next_lv % 2 == 0:
		def.projectile_count = mini(5, def.projectile_count + 1)
	elif id == &"wind" and next_lv % 2 == 0:
		def.projectile_count = mini(7, def.projectile_count + 1)

	_current_element_id = id
	_player.current_spell = def
	_refresh_element_buttons()
	_level_up_open = false
	get_tree().paused = false


func _on_player_health_changed(current: float, max_val: float) -> void:
	_hp_bar.max_value = max_val
	_hp_bar.value = current
	_hp_label.text = "Can: %d / %d" % [int(ceil(current)), int(max_val)]


func _on_player_died() -> void:
	_game_over = true
	_joystick.reset()
	var mins := int(_elapsed) / 60
	var secs := int(_elapsed) % 60
	_gameover_summary.text = "Sv. %d  •  Süre: %02d:%02d  •  Leş: %d" % [_level, mins, secs, _kills]
	_gameover_panel.visible = true


func _toggle_pause() -> void:
	if _game_over or _level_up_open:
		return
	var next_paused := not get_tree().paused
	get_tree().paused = next_paused
	_pause_panel.visible = next_paused
	if next_paused:
		_joystick.reset()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		_toggle_pause()
	elif event.is_action_pressed("toggle_fullscreen"):
		var mode := DisplayServer.window_get_mode()
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED if mode == DisplayServer.WINDOW_MODE_FULLSCREEN else DisplayServer.WINDOW_MODE_FULLSCREEN)


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		if not _game_over and not _level_up_open:
			_toggle_pause()
	elif what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		if not _game_over and not _level_up_open and not get_tree().paused:
			_toggle_pause()
