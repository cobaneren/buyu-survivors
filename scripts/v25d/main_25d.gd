extends Node3D

## Vertical slice orchestrator for the 2.5D Android-first Büyü Survivors prototype.

@onready var _camera: Camera3D = $Camera3D
@onready var _floor: MeshInstance3D = $ArenaFloor
@onready var _player: Player25D = $Player25D
@onready var _enemy_pool: Pool3D = $Pools/EnemyPool
@onready var _projectile_pool: Pool3D = $Pools/ProjectilePool
@onready var _ground_mark_pool: Pool3D = $Pools/GroundMarkPool
@onready var _hud_layer: CanvasLayer = $HUDLayer
@onready var _joystick: FloatingJoystick = $HUDLayer/FloatingJoystick

var _elements: Dictionary = {}
var _current_element_id: StringName = &"water"

var _spawn_timer: float = 0.7
var _elapsed: float = 0.0
var _kills: int = 0
var _game_over: bool = false

# Camera follow settings (-50° pitch, narrow FOV 30°)
var _cam_offset: Vector3 = Vector3(0.0, 19.5, 16.35)

# HUD refs
var _hud_margin: MarginContainer
var _hp_bar: ProgressBar
var _hp_label: Label
var _stats_label: Label
var _reaction_label: Label
var _reaction_timer: float = 0.0
var _element_buttons: Dictionary = {}
var _pause_panel: PanelContainer
var _gameover_panel: PanelContainer
var _gameover_summary: Label


func _ready() -> void:
	_elements = SpellDefinition.create_default_elements()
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
		sun.shadow_enabled = false # Blob shadows on QuadMesh for stable 60 FPS mobile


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

	var hp_box := VBoxContainer.new()
	hp_box.custom_minimum_size = Vector2(220, 0)
	hp_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top_hbox.add_child(hp_box)

	_hp_bar = ProgressBar.new()
	_hp_bar.max_value = 100.0
	_hp_bar.value = 100.0
	_hp_bar.show_percentage = false
	_hp_bar.custom_minimum_size = Vector2(220, 22)
	var hp_fill := StyleBoxFlat.new()
	hp_fill.bg_color = Color(0.92, 0.25, 0.36, 1.0)
	hp_fill.corner_radius_top_left = 6
	hp_fill.corner_radius_top_right = 6
	hp_fill.corner_radius_bottom_left = 6
	hp_fill.corner_radius_bottom_right = 6
	var hp_bg := StyleBoxFlat.new()
	hp_bg.bg_color = Color(0.08, 0.08, 0.12, 0.85)
	hp_bg.corner_radius_top_left = 6
	hp_bg.corner_radius_top_right = 6
	hp_bg.corner_radius_bottom_left = 6
	hp_bg.corner_radius_bottom_right = 6
	_hp_bar.add_theme_stylebox_override("fill", hp_fill)
	_hp_bar.add_theme_stylebox_override("background", hp_bg)
	hp_box.add_child(_hp_bar)

	_hp_label = Label.new()
	_hp_label.text = "Can: 100 / 100"
	_hp_label.add_theme_font_size_override("font_size", 14)
	hp_box.add_child(_hp_label)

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

	# Bottom element selector bar for quick testing
	var elem_bar := HBoxContainer.new()
	elem_bar.alignment = BoxContainer.ALIGNMENT_CENTER
	elem_bar.add_theme_constant_override("separation", 10)
	elem_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root_vbox.add_child(elem_bar)

	for id in [&"fire", &"water", &"earth", &"wind"]:
		var def := _elements[id] as SpellDefinition
		var btn := Button.new()
		btn.text = def.display_name
		btn.custom_minimum_size = Vector2(104, 50)
		btn.focus_mode = Control.FOCUS_NONE
		btn.pressed.connect(_select_element.bind(id))
		_element_buttons[id] = btn
		elem_bar.add_child(btn)
	_refresh_element_buttons()

	_pause_panel = _build_overlay_panel("Duraklatıldı", "Devam Et", _toggle_pause, "Yeniden Başlat", _start_run)
	_gameover_panel = _build_overlay_panel("Yenildin", "Yeniden Başlat", _start_run, "", Callable())
	_gameover_summary = _gameover_panel.get_node("VBox/Summary") as Label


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
	_game_over = false
	_elapsed = 0.0
	_kills = 0
	_spawn_timer = 0.5
	_pause_panel.visible = false
	_gameover_panel.visible = false
	_joystick.reset()
	_enemy_pool.release_all()
	_projectile_pool.release_all()
	_ground_mark_pool.release_all()
	_player.reset_state()
	_camera.global_position = _player.global_position + _cam_offset
	# Spawn a few initial grotesque enemies so the screen feels alive right away
	for _i in range(4):
		_spawn_enemy()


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
		var rate := maxf(0.28, 1.05 - _elapsed * 0.012)
		_spawn_timer = rate

	# Smooth camera follow on XZ plane
	var desired_cam := _player.global_position + _cam_offset
	_camera.global_position = _camera.global_position.lerp(desired_cam, clampf(delta * 7.5, 0.0, 1.0))

	var mins := int(_elapsed) / 60
	var secs := int(_elapsed) % 60
	_stats_label.text = "%02d:%02d  |  Leş: %d  |  %d FPS" % [mins, secs, _kills, Engine.get_frames_per_second()]


func _spawn_enemy() -> void:
	if _enemy_pool.get_active().size() >= 65:
		return
	var enemy := _enemy_pool.acquire() as Enemy25D
	if enemy == null:
		return
	var angle := randf() * TAU
	var dist := randf_range(11.5, 14.5)
	var pos := _player.global_position + Vector3(cos(angle) * dist, 0.0, sin(angle) * dist)
	pos.x = clampf(pos.x, -25.0, 25.0)
	pos.z = clampf(pos.z, -25.0, 25.0)
	var hp_mult := 1.0 + _elapsed * 0.015
	var spd_mult := clampf(1.0 + _elapsed * 0.004, 1.0, 1.45)
	enemy.spawn(_enemy_pool, _player, pos, hp_mult, spd_mult)


func _on_player_cast_requested(origin: Vector3, target_pos: Vector3, def: SpellDefinition) -> void:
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
		mark.activate(_ground_mark_pool, origin, def.color, 0.7, 0.25, 0.28, 1.5)


func _on_projectile_hit_enemy(enemy_node: Node3D, def: SpellDefinition, hit_pos: Vector3) -> void:
	var enemy := enemy_node as Enemy25D
	if enemy == null or not enemy.is_alive():
		return

	var push_dir := Vector3(enemy.global_position.x - _player.global_position.x, 0.0, enemy.global_position.z - _player.global_position.z)

	# Check AlchemySystem reaction with per-enemy cooldown guard
	var reaction := AlchemySystem.try_react(enemy.element_tag, def.element_id, enemy.reaction_cooldown)
	if not reaction.is_empty():
		enemy.trigger_reaction_cooldown()
		_trigger_reaction_aoe(hit_pos, def.damage, reaction)
	else:
		enemy.apply_hit(def.damage, push_dir, def.knockback, def.cc_slow, def.cc_duration, def.element_id)

	var mark := _ground_mark_pool.acquire() as GroundMark25D
	if mark != null:
		mark.activate(_ground_mark_pool, enemy.global_position, def.color, def.radius * 0.9, 0.36, 0.32, 1.45)


func _trigger_reaction_aoe(center: Vector3, base_damage: float, reaction: Dictionary) -> void:
	var radius: float = reaction.get("radius", 2.2)
	var r_sq := radius * radius
	var dmg: float = base_damage * reaction.get("damage_mult", 1.3)
	var col: Color = reaction.get("color", Color.WHITE)
	var knock: float = reaction.get("knockback", 5.0)
	var slow: float = reaction.get("slow", 0.35)
	var slow_dur: float = reaction.get("slow_duration", 1.5)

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

	_reaction_label.text = String(reaction.get("name", "Tepkime!"))
	_reaction_label.modulate = col
	_reaction_timer = 1.0


func _on_enemy_died(_enemy: Enemy25D, pos: Vector3) -> void:
	_kills += 1
	var mark := _ground_mark_pool.acquire() as GroundMark25D
	if mark != null:
		mark.activate(_ground_mark_pool, pos, Color(0.85, 0.8, 0.95, 1.0), 0.75, 0.3, 0.3, 1.6)


func _on_player_health_changed(current: float, max_val: float) -> void:
	_hp_bar.max_value = max_val
	_hp_bar.value = current
	_hp_label.text = "Can: %d / %d" % [int(ceil(current)), int(max_val)]


func _on_player_died() -> void:
	_game_over = true
	_joystick.reset()
	var mins := int(_elapsed) / 60
	var secs := int(_elapsed) % 60
	_gameover_summary.text = "Süre: %02d:%02d  •  Leş: %d" % [mins, secs, _kills]
	_gameover_panel.visible = true


func _toggle_pause() -> void:
	if _game_over:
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
		if not _game_over:
			_toggle_pause()
	elif what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		if not _game_over and not get_tree().paused:
			_toggle_pause()
