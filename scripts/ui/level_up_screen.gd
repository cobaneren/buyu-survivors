class_name LevelUpScreen
extends Control

## Seviye atlayınca çıkan 3 parçadan 1 seçme ekranı.
## Mobil için büyük dokunulabilir kartlar, PC için fare/klavye seçimi destekler.

signal option_selected(option: Dictionary)

@onready var _title_label: Label = $SafeArea/Center/Container/TitleLabel
@onready var _cards_row: HBoxContainer = $SafeArea/Center/Container/CardsRow

var _options: Array[Dictionary] = []
var _buttons: Array[Button] = []


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for child: Node in _cards_row.get_children():
		if child is Button:
			var btn: Button = child as Button
			var idx: int = _buttons.size()
			btn.pressed.connect(func() -> void: _select_index(idx))
			_buttons.append(btn)
	close_screen()


func open_screen(new_level: int, options: Array[Dictionary]) -> void:
	_options = options
	_title_label.text = "Seviye %d!  Bir parça seç:" % new_level

	for i: int in range(_buttons.size()):
		var btn: Button = _buttons[i]
		if i < _options.size():
			var opt: Dictionary = _options[i]
			btn.visible = true
			btn.text = "[%s]\n\n%s\n\n%s" % [
				str(opt.get("tag", "")),
				str(opt.get("title", "")),
				str(opt.get("desc", ""))
			]
			var accent: Color = opt.get("color", Color(0.35, 0.72, 1.0)) as Color
			btn.add_theme_color_override("font_color", Color.WHITE)
			btn.modulate = Color.WHITE.lerp(accent, 0.16)
		else:
			btn.visible = false

	visible = true
	if not _buttons.is_empty() and _buttons[0].visible:
		_buttons[0].grab_focus()


func close_screen() -> void:
	visible = false


func _select_index(idx: int) -> void:
	if idx < 0 or idx >= _options.size():
		return
	var chosen: Dictionary = _options[idx]
	close_screen()
	option_selected.emit(chosen)
