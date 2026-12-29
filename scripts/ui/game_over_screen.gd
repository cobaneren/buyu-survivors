class_name GameOverScreen
extends Control

## Oyun bitti ekranı: süre/düşman özeti ve büyük Yeniden Başlat butonu.

signal restart_pressed

@onready var _summary_label: Label = $Center/Panel/VBox/SummaryLabel
@onready var _restart_button: Button = $Center/Panel/VBox/RestartButton


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_restart_button.pressed.connect(func() -> void: restart_pressed.emit())
	close_screen()


func open_screen(elapsed_seconds: float, kills: int) -> void:
	var total_sec: int = int(elapsed_seconds)
	var mins: int = total_sec / 60
	var secs: int = total_sec % 60
	_summary_label.text = "Süre: %02d:%02d   |   Düşman: %d" % [mins, secs, kills]
	visible = true
	_restart_button.grab_focus()


func close_screen() -> void:
	visible = false
