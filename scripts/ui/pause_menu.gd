class_name PauseMenu
extends Control

## Duraklatma menüsü: Devam Et, Yeniden Başlat, PC için Tam Ekran geçişi.

signal resume_pressed
signal restart_pressed
signal fullscreen_pressed

@onready var _resume_button: Button = $Center/Panel/VBox/ResumeButton
@onready var _restart_button: Button = $Center/Panel/VBox/RestartButton
@onready var _fullscreen_button: Button = $Center/Panel/VBox/FullscreenButton


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_resume_button.pressed.connect(func() -> void: resume_pressed.emit())
	_restart_button.pressed.connect(func() -> void: restart_pressed.emit())
	_fullscreen_button.pressed.connect(_on_fullscreen_pressed)
	_fullscreen_button.visible = not PlatformHelper.is_mobile()
	close_menu()


func open_menu() -> void:
	visible = true
	_update_fullscreen_text()
	_resume_button.grab_focus()


func close_menu() -> void:
	visible = false


func _on_fullscreen_pressed() -> void:
	fullscreen_pressed.emit()
	_update_fullscreen_text()


func _update_fullscreen_text() -> void:
	if _fullscreen_button.visible:
		_fullscreen_button.text = "Pencere Modu (F11)" if PlatformHelper.is_fullscreen() else "Tam Ekran (F11)"
