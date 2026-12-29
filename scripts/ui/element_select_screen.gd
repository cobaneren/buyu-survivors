class_name ElementSelectScreen
extends Control

## Oyun başlangıcında 4 temel elementten (Ateş, Su, Toprak, Rüzgâr) birini seçme ekranı.

signal element_selected(element_id: String)

@onready var _cards_row: HBoxContainer = $SafeArea/Center/Container/CardsRow

var _buttons: Array[Button] = []


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	var i: int = 0
	for child: Node in _cards_row.get_children():
		if child is Button and i < ElementRegistry.BASE_ELEMENTS.size():
			var btn: Button = child as Button
			var el_id: String = ElementRegistry.BASE_ELEMENTS[i]
			var el_data: Dictionary = ElementRegistry.get_element(el_id)
			var first_name: String = ElementRegistry.get_spell_name(el_id, 1)
			var max_name: String = ElementRegistry.get_spell_name(el_id, ElementRegistry.get_max_tier(el_id))
			btn.text = "%s\n\n%s\n→ %s\n\n%s" % [
				str(el_data.get("label", el_id)),
				first_name,
				max_name,
				str(el_data.get("trait", ""))
			]
			var col: Color = el_data.get("color", Color.WHITE) as Color
			btn.modulate = Color.WHITE.lerp(col, 0.25)
			btn.pressed.connect(func() -> void: _pick(el_id))
			_buttons.append(btn)
			i += 1
	close_screen()


func open_screen() -> void:
	visible = true
	if not _buttons.is_empty():
		_buttons[0].grab_focus()


func close_screen() -> void:
	visible = false


func _pick(element_id: String) -> void:
	close_screen()
	element_selected.emit(element_id)
