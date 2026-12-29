class_name LevelUpScreen
extends Control

## Çift modlu ödül ekranı:
## 1) Normal Seviye Atlama: Sabit 4 element (Ateş, Su, Toprak, Rüzgâr) + varsa hazır KARIŞIM butonları.
## 2) Elit / Boss Ödülü: 3 rastgele OP etki kartı (Bölün, Büyü, Ölünce, Süre Dolunca vb.).

signal option_selected(option: Dictionary)

@onready var _title_label: Label = $SafeArea/Center/Container/TitleLabel
@onready var _cards_row: HBoxContainer = $SafeArea/Center/Container/CardsRow
@onready var _fusion_row: HBoxContainer = $SafeArea/Center/Container/FusionRow

var _options: Array[Dictionary] = []
var _fusion_options: Array[Dictionary] = []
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


func open_element_level_up(new_level: int, elements: Array[Dictionary], fusions: Array[Dictionary]) -> void:
	_options = elements
	_fusion_options = fusions
	_title_label.text = "Seviye %d!  Element seç:" % new_level
	_render_cards(_options)
	_render_fusions(_fusion_options)
	visible = true
	_focus_first_enabled()


func open_boss_reward(rewards: Array[Dictionary]) -> void:
	_options = rewards
	_fusion_options = []
	_title_label.text = "Elit Ödülü!  Güçlü bir etki seç:"
	_render_cards(_options)
	_render_fusions([])
	visible = true
	_focus_first_enabled()


func _render_cards(cards: Array[Dictionary]) -> void:
	for i: int in range(_buttons.size()):
		var btn: Button = _buttons[i]
		if i < cards.size():
			var opt: Dictionary = cards[i]
			var is_disabled: bool = bool(opt.get("disabled", false))
			btn.visible = true
			btn.disabled = is_disabled
			btn.text = "[%s]\n\n%s\n\n%s" % [
				str(opt.get("tag", "")),
				str(opt.get("title", "")),
				str(opt.get("desc", ""))
			]
			var accent: Color = opt.get("color", Color(0.35, 0.72, 1.0)) as Color
			btn.add_theme_color_override("font_color", Color.WHITE)
			btn.modulate = Color(0.55, 0.55, 0.6, 0.7) if is_disabled else Color.WHITE.lerp(accent, 0.24)
		else:
			btn.visible = false


func _render_fusions(fusions: Array[Dictionary]) -> void:
	for child: Node in _fusion_row.get_children():
		child.queue_free()

	_fusion_row.visible = not fusions.is_empty()
	for i: int in range(fusions.size()):
		var opt: Dictionary = fusions[i]
		var btn: Button = Button.new()
		btn.custom_minimum_size = Vector2(360, 66)
		btn.add_theme_font_size_override("font_size", 18)
		btn.text = "%s\n%s" % [str(opt.get("title", "")), str(opt.get("desc", ""))]
		var accent: Color = opt.get("color", Color(1.0, 0.85, 0.25)) as Color
		btn.modulate = Color.WHITE.lerp(accent, 0.30)
		var captured_opt: Dictionary = opt
		btn.pressed.connect(func() -> void:
			close_screen()
			option_selected.emit(captured_opt)
		)
		_fusion_row.add_child(btn)


func _focus_first_enabled() -> void:
	for btn: Button in _buttons:
		if btn.visible and not btn.disabled:
			btn.grab_focus()
			return


func close_screen() -> void:
	visible = false


func _select_index(idx: int) -> void:
	if idx < 0 or idx >= _options.size():
		return
	var chosen: Dictionary = _options[idx]
	if bool(chosen.get("disabled", false)) or str(chosen.get("id", "")) == "none":
		return
	close_screen()
	option_selected.emit(chosen)
