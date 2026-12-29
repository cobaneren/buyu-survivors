class_name GameController
extends Node

## Oyunun ana durum yöneticisi (SELECT_ELEMENT / PLAYING / PAUSED / LEVEL_UP / GAME_OVER).
## Adım 7: Distinct weapon casts (SkyBlast, OrbitStone, LightningBolt), DamageNumbers,
## DeathBursts, 4 düşman tipi ve sentez ses efektleri (SoundFX) bağlandı.

enum State { SELECT_ELEMENT, PLAYING, PAUSED, LEVEL_UP, GAME_OVER }

@export var player_path: NodePath
@export var enemy_pool_path: NodePath
@export var projectile_pool_path: NodePath
@export var spell_pulse_pool_path: NodePath
@export var hazard_zone_pool_path: NodePath
@export var sky_blast_pool_path: NodePath
@export var lightning_pool_path: NodePath
@export var damage_num_pool_path: NodePath
@export var death_burst_pool_path: NodePath
@export var xp_gem_pool_path: NodePath
@export var orbit_stone_path: NodePath
@export var sfx_path: NodePath
@export var enemy_spawner_path: NodePath
@export var level_system_path: NodePath
@export var hud_path: NodePath
@export var joystick_path: NodePath
@export var pause_menu_path: NodePath
@export var level_up_screen_path: NodePath
@export var element_select_screen_path: NodePath
@export var game_over_screen_path: NodePath

var state: State = State.SELECT_ELEMENT
var elapsed_time: float = 0.0
var kill_count: int = 0

var _player: Player
var _enemy_pool: NodePool
var _projectile_pool: NodePool
var _spell_pulse_pool: NodePool
var _hazard_zone_pool: NodePool
var _sky_blast_pool: NodePool
var _lightning_pool: NodePool
var _damage_num_pool: NodePool
var _death_burst_pool: NodePool
var _xp_gem_pool: NodePool
var _orbit_stone: OrbitStone
var _sfx: SoundFX
var _enemy_spawner: EnemySpawner
var _level_system: LevelSystem
var _loadout: SpellLoadout = SpellLoadout.new()
var _hud: HUD
var _joystick: TouchJoystick
var _pause_menu: PauseMenu
var _level_up_screen: LevelUpScreen
var _element_select_screen: ElementSelectScreen
var _game_over_screen: GameOverScreen
var _current_level_up_number: int = 1
var _pending_boss_rewards: int = 0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS

	_player = get_node(player_path) as Player
	_enemy_pool = get_node(enemy_pool_path) as NodePool
	_projectile_pool = get_node(projectile_pool_path) as NodePool
	_spell_pulse_pool = get_node(spell_pulse_pool_path) as NodePool
	_hazard_zone_pool = get_node(hazard_zone_pool_path) as NodePool
	_sky_blast_pool = get_node(sky_blast_pool_path) as NodePool
	_lightning_pool = get_node(lightning_pool_path) as NodePool
	_damage_num_pool = get_node(damage_num_pool_path) as NodePool
	_death_burst_pool = get_node(death_burst_pool_path) as NodePool
	_xp_gem_pool = get_node(xp_gem_pool_path) as NodePool
	_orbit_stone = get_node(orbit_stone_path) as OrbitStone
	_sfx = get_node(sfx_path) as SoundFX
	_enemy_spawner = get_node(enemy_spawner_path) as EnemySpawner
	_level_system = get_node(level_system_path) as LevelSystem
	_hud = get_node(hud_path) as HUD
	_joystick = get_node(joystick_path) as TouchJoystick
	_pause_menu = get_node(pause_menu_path) as PauseMenu
	_level_up_screen = get_node(level_up_screen_path) as LevelUpScreen
	_element_select_screen = get_node(element_select_screen_path) as ElementSelectScreen
	_game_over_screen = get_node(game_over_screen_path) as GameOverScreen

	_orbit_stone.setup(_player, _enemy_pool, _spell_pulse_pool, _sfx)
	_player.setup(
		_enemy_pool,
		_projectile_pool,
		_spell_pulse_pool,
		_hazard_zone_pool,
		_sky_blast_pool,
		_lightning_pool,
		_orbit_stone,
		_sfx,
		_loadout,
		_joystick
	)
	_player.health_changed.connect(_on_player_health_changed)
	_player.died.connect(_on_player_died)

	_enemy_spawner.setup(_player, _enemy_pool, _damage_num_pool, _death_burst_pool, _sfx, _on_enemy_killed)
	_level_system.xp_changed.connect(_on_xp_changed)
	_level_system.level_up.connect(_on_level_up)

	_hud.pause_pressed.connect(toggle_pause)
	_pause_menu.resume_pressed.connect(resume_game)
	_pause_menu.restart_pressed.connect(restart_game)
	_pause_menu.fullscreen_pressed.connect(PlatformHelper.toggle_fullscreen)
	_level_up_screen.option_selected.connect(_on_upgrade_selected)
	_element_select_screen.element_selected.connect(_on_starting_element_selected)
	_game_over_screen.restart_pressed.connect(restart_game)

	restart_game()


func _process(delta: float) -> void:
	if state == State.PLAYING:
		elapsed_time += delta
		_hud.update_stats(elapsed_time, kill_count)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("toggle_fullscreen"):
		PlatformHelper.toggle_fullscreen()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("pause"):
		toggle_pause()
		get_viewport().set_input_as_handled()


func _notification(what: int) -> void:
	match what:
		NOTIFICATION_WM_GO_BACK_REQUEST:
			if state == State.PLAYING:
				pause_game()
			elif state == State.PAUSED:
				resume_game()
		NOTIFICATION_APPLICATION_PAUSED:
			if state == State.PLAYING:
				pause_game()


func toggle_pause() -> void:
	if state == State.PLAYING:
		pause_game()
	elif state == State.PAUSED:
		resume_game()


func pause_game() -> void:
	if state != State.PLAYING:
		return
	state = State.PAUSED
	get_tree().paused = true
	if _joystick != null:
		_joystick.reset_stick()
	_pause_menu.open_menu()


func resume_game() -> void:
	if state != State.PAUSED:
		return
	state = State.PLAYING
	get_tree().paused = false
	_pause_menu.close_menu()


func restart_game() -> void:
	state = State.SELECT_ELEMENT
	elapsed_time = 0.0
	kill_count = 0
	_pending_boss_rewards = 0
	get_tree().paused = true

	_enemy_pool.release_all()
	_projectile_pool.release_all()
	_spell_pulse_pool.release_all()
	_hazard_zone_pool.release_all()
	_sky_blast_pool.release_all()
	_lightning_pool.release_all()
	_damage_num_pool.release_all()
	_death_burst_pool.release_all()
	_xp_gem_pool.release_all()
	_enemy_spawner.reset_spawner()
	_loadout.reset("water")
	_player.reset_player()
	_level_system.reset()
	if _joystick != null:
		_joystick.reset_stick()

	_pause_menu.close_menu()
	_level_up_screen.close_screen()
	_game_over_screen.close_screen()
	_hud.update_health(_player.current_hp, _player.max_hp)
	_hud.update_slots(_loadout)
	_hud.update_stats(elapsed_time, kill_count)
	_element_select_screen.open_screen()


func _on_starting_element_selected(element_id: String) -> void:
	_loadout.reset(element_id)
	_hud.update_slots(_loadout)
	_player.sync_orbit_stones()
	_player.queue_redraw()
	state = State.PLAYING
	get_tree().paused = false


func _on_player_health_changed(current: int, maximum: int) -> void:
	_hud.update_health(current, maximum)


func _on_player_died() -> void:
	state = State.GAME_OVER
	get_tree().paused = true
	if _joystick != null:
		_joystick.reset_stick()
	_pause_menu.close_menu()
	_level_up_screen.close_screen()
	_element_select_screen.close_screen()
	_game_over_screen.open_screen(elapsed_time, kill_count)


func _on_enemy_killed(death_pos: Vector2, xp_amount: int, is_elite: bool = false) -> void:
	kill_count += 1
	_hud.update_stats(elapsed_time, kill_count)
	var gem: XpGem = _xp_gem_pool.acquire() as XpGem
	if gem != null:
		gem.spawn(_xp_gem_pool, _player, death_pos, xp_amount, _on_xp_gem_collected)
	if is_elite and state != State.GAME_OVER:
		_pending_boss_rewards += 1
		if state == State.PLAYING:
			_open_next_boss_reward()


func _on_xp_gem_collected(amount: int) -> void:
	if state == State.GAME_OVER:
		return
	if _sfx != null:
		_sfx.play("xp", 0.14)
	_level_system.add_xp(amount)
	if state == State.PLAYING and _level_system.has_pending_level_up():
		_level_system.consume_pending_level_up()


func _on_xp_changed(current_xp: int, xp_needed: int, level: int) -> void:
	_hud.update_xp(current_xp, xp_needed, level)


func _on_level_up(new_level: int) -> void:
	state = State.LEVEL_UP
	_current_level_up_number = new_level
	get_tree().paused = true
	if _sfx != null:
		_sfx.play("level_up", 0.03)
	if _joystick != null:
		_joystick.reset_stick()
	_pause_menu.close_menu()
	_level_up_screen.open_element_level_up(
		new_level,
		UpgradeCatalog.get_element_choices(_loadout),
		UpgradeCatalog.get_fusion_choices(_loadout)
	)


func _open_next_boss_reward() -> void:
	if _pending_boss_rewards <= 0:
		return
	_pending_boss_rewards -= 1
	state = State.LEVEL_UP
	get_tree().paused = true
	if _sfx != null:
		_sfx.play("level_up", 0.03)
	if _joystick != null:
		_joystick.reset_stick()
	_pause_menu.close_menu()
	_level_up_screen.open_boss_reward(UpgradeCatalog.pick_boss_reward_options(_loadout, 3))


func _on_upgrade_selected(option: Dictionary) -> void:
	var id: String = str(option.get("id", ""))
	if id.begins_with("add_"):
		_loadout.add_spell(id.trim_prefix("add_"))
	elif id.begins_with("evolve_"):
		var idx: int = int(id.trim_prefix("evolve_"))
		_loadout.evolve_slot(idx)
	elif id.begins_with("fuse_"):
		var parts: PackedStringArray = id.trim_prefix("fuse_").split("_")
		if parts.size() == 2:
			_loadout.fuse_slots(int(parts[0]), int(parts[1]))
	elif id.begins_with("trig_"):
		_loadout.add_trigger(id.trim_prefix("trig_"))
	elif id.begins_with("mod_"):
		_loadout.add_modifier(id.trim_prefix("mod_"))
	else:
		_player.apply_upgrade(id)

	_hud.update_slots(_loadout)
	_player.sync_orbit_stones()
	_player.queue_redraw()
	_finish_level_up()


func _finish_level_up() -> void:
	if _pending_boss_rewards > 0:
		_open_next_boss_reward()
	elif _level_system.has_pending_level_up():
		_level_system.consume_pending_level_up()
	else:
		state = State.PLAYING
		get_tree().paused = false
