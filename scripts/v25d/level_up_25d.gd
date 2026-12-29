class_name LevelUp25D
extends PanelContainer

## Zero-RNG mobile-friendly Level-Up modal showing all 4 elements.
## Clearly distinguishes NEW element unlock vs. upgrading an active auto-cast slot.

signal element_picked(element_id: StringName)

var _buttons: Dictionary = {}
var _level_label: Label


func _init() -> void:
	visible = false
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	custom_minimum_size = Vector2(620, 270)
	grow_horizontal = Control.GROW_DIRECTION_BOTH
	grow_vertical = Control.GROW_DIRECTION_BOTH

	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.07, 0.07, 0.11, 0.96)
	style.border_color = Color(0.95, 0.78, 0.32, 0.92)
	style.set_border_width_all(2)
	style.set_corner_radius_all(14)
	style.set_content_margin_all(22)
	add_theme_stylebox_override("panel", style)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 14)
	add_child(vbox)

	var title := Label.new()
	title.text = "Seviye Atladın!"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 28)
	title.modulate = Color(1.0, 0.88, 0.42, 1.0)
	vbox.add_child(title)

	_level_label = Label.new()
	_level_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_level_label.add_theme_font_size_override("font_size", 15)
	vbox.add_child(_level_label)

	var grid := HBoxContainer.new()
	grid.alignment = BoxContainer.ALIGNMENT_CENTER
	grid.add_theme_constant_override("separation", 12)
	vbox.add_child(grid)

	for id in [&"fire", &"water", &"earth", &"wind"]:
		var btn := Button.new()
		btn.custom_minimum_size = Vector2(138, 128)
		btn.focus_mode = Control.FOCUS_NONE
		btn.add_theme_font_size_override("font_size", 14)
		btn.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		btn.pressed.connect(func() -> void:
			visible = false
			element_picked.emit(id)
		)
		_buttons[id] = btn
		grid.add_child(btn)


func open_for_level(level: int, elements: Dictionary, player: Player25D) -> void:
	_level_label.text = "Sv. %d  •  Yeni büyü ekle veya mevcut büyüyü güçlendir (otomatik atış)" % level
	for id in [&"fire", &"water", &"earth", &"wind"]:
		var def := elements[id] as SpellDefinition
		var slot := player.get_slot(id)
		var btn := _buttons[id] as Button
		var role := _role_text(def.delivery_type)
		if slot == null:
			btn.text = "%s\nYENİ BÜYÜ\n%s\n(Otomatik eklenir)" % [def.display_name, role]
		else:
			btn.text = "%s\nSv. %d → %d\n%s\n%s" % [def.display_name, slot.level, slot.level + 1, role, slot.get_upgrade_preview()]

		var style := StyleBoxFlat.new()
		style.bg_color = def.color.darkened(0.62 if slot == null else 0.72)
		style.border_color = def.color if slot == null else def.color.lightened(0.18)
		style.set_border_width_all(3 if slot == null else 2)
		style.set_corner_radius_all(10)
		style.set_content_margin_all(10)
		btn.add_theme_stylebox_override("normal", style)
		btn.add_theme_stylebox_override("hover", style)
		btn.add_theme_stylebox_override("pressed", style)
	visible = true


static func _role_text(dt: SpellDefinition.DeliveryType) -> String:
	match dt:
		SpellDefinition.DeliveryType.SKY_STRIKE:
			return "Gök Darbesi"
		SpellDefinition.DeliveryType.PROJECTILE:
			return "Delici Damla"
		SpellDefinition.DeliveryType.ZONE:
			return "Deprem Halkası"
		SpellDefinition.DeliveryType.CHAIN:
			return "Bıçak Yelpazesi"
		_:
			return "Büyü"
