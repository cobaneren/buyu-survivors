class_name HUD
extends Control

## Çentik uyumlu (safe area) oyun içi bilgi paneli, 4 büyü slotu ve büyük duraklatma butonu.

signal pause_pressed

@onready var _safe_area: MarginContainer = $SafeArea
@onready var _hp_bar: ProgressBar = $SafeArea/TopBar/HealthBox/HealthBar
@onready var _hp_label: Label = $SafeArea/TopBar/HealthBox/HealthLabel
@onready var _xp_bar: ProgressBar = $SafeArea/TopBar/HealthBox/XpBar
@onready var _xp_label: Label = $SafeArea/TopBar/HealthBox/XpLabel
@onready var _timer_label: Label = $SafeArea/TopBar/StatsBox/TimerKillsRow/TimerLabel
@onready var _kills_label: Label = $SafeArea/TopBar/StatsBox/TimerKillsRow/KillsLabel
@onready var _slots_row: HBoxContainer = $SafeArea/TopBar/StatsBox/SlotsRow
@onready var _pause_button: Button = $SafeArea/TopBar/PauseButton

var _slot_panels: Array[PanelContainer] = []
var _slot_labels: Array[Label] = []


func _ready() -> void:
	for child: Node in _slots_row.get_children():
		if child is PanelContainer:
			var panel: PanelContainer = child as PanelContainer
			var lbl: Label = panel.get_node_or_null("Label") as Label
			_slot_panels.append(panel)
			_slot_labels.append(lbl)
	_pause_button.pressed.connect(func() -> void: pause_pressed.emit())
	get_viewport().size_changed.connect(_apply_safe_area)
	_apply_safe_area()


func update_health(current: int, maximum: int) -> void:
	_hp_bar.max_value = maximum
	_hp_bar.value = current
	_hp_label.text = "Can: %d / %d" % [current, maximum]


func update_xp(current: int, needed: int, level: int) -> void:
	_xp_bar.max_value = maxi(1, needed)
	_xp_bar.value = current
	_xp_label.text = "Seviye %d  (%d / %d XP)" % [level, current, needed]


func update_slots(loadout: SpellLoadout) -> void:
	for i: int in range(_slot_panels.size()):
		var panel: PanelContainer = _slot_panels[i]
		var lbl: Label = _slot_labels[i]
		if loadout != null and i < loadout.slots.size():
			var s: SpellSlot = loadout.slots[i]
			var el_col: Color = s.get_element_data().get("color", Color.WHITE) as Color
			lbl.text = "%s\nLv %d" % [s.get_spell_name(), s.tier]
			lbl.add_theme_color_override("font_color", Color.WHITE)
			panel.modulate = Color.WHITE.lerp(el_col, 0.35)
		else:
			lbl.text = "Boş Yuva"
			lbl.add_theme_color_override("font_color", Color(0.65, 0.72, 0.82, 0.65))
			panel.modulate = Color(1.0, 1.0, 1.0, 0.55)


func update_stats(elapsed_seconds: float, kills: int) -> void:
	var total_sec: int = int(elapsed_seconds)
	var mins: int = total_sec / 60
	var secs: int = total_sec % 60
	_timer_label.text = "%02d:%02d" % [mins, secs]
	_kills_label.text = "Düşman: %d" % kills


func _apply_safe_area() -> void:
	PlatformHelper.apply_safe_area(_safe_area, 18)
