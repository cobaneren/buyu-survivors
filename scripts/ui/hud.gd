class_name HUD
extends Control

## Çentik uyumlu (safe area) oyun içi bilgi paneli ve büyük duraklatma butonu.

signal pause_pressed

@onready var _safe_area: MarginContainer = $SafeArea
@onready var _hp_bar: ProgressBar = $SafeArea/TopBar/HealthBox/HealthBar
@onready var _hp_label: Label = $SafeArea/TopBar/HealthBox/HealthLabel
@onready var _timer_label: Label = $SafeArea/TopBar/StatsBox/TimerLabel
@onready var _kills_label: Label = $SafeArea/TopBar/StatsBox/KillsLabel
@onready var _pause_button: Button = $SafeArea/TopBar/PauseButton


func _ready() -> void:
	_pause_button.pressed.connect(func() -> void: pause_pressed.emit())
	get_viewport().size_changed.connect(_apply_safe_area)
	_apply_safe_area()


func update_health(current: int, maximum: int) -> void:
	_hp_bar.max_value = maximum
	_hp_bar.value = current
	_hp_label.text = "Can: %d / %d" % [current, maximum]


func update_stats(elapsed_seconds: float, kills: int) -> void:
	var total_sec: int = int(elapsed_seconds)
	var mins: int = total_sec / 60
	var secs: int = total_sec % 60
	_timer_label.text = "%02d:%02d" % [mins, secs]
	_kills_label.text = "Düşman: %d" % kills


func _apply_safe_area() -> void:
	PlatformHelper.apply_safe_area(_safe_area, 18)
