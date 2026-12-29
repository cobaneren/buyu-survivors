class_name SpellRecipe
extends RefCounted

## Büyü bileşimi: Çekirdek + Tetikleyici + Dönüştürücü.
## Zincir kuralı: Bir büyü zinciri en fazla MAX_CHAIN_TRIGGERS (6) kez tetiklenebilir.

const MAX_CHAIN_TRIGGERS: int = 6

var core_id: String = "water"
var triggers: Array[String] = ["on_hit"]
var modifiers: Array[String] = []


func reset() -> void:
	core_id = "water"
	triggers = ["on_hit"]
	modifiers = []


func has_trigger(id: String) -> bool:
	return triggers.has(id)


func has_modifier(id: String) -> bool:
	return modifiers.has(id)


func add_trigger(id: String) -> void:
	if not triggers.has(id):
		triggers.append(id)


func add_modifier(id: String) -> void:
	if not modifiers.has(id):
		modifiers.append(id)


func get_summary_text() -> String:
	var core_name: String = "Su Damlası"
	var trig_names: PackedStringArray = PackedStringArray()
	for t: String in triggers:
		trig_names.append(_trigger_label(t))

	var mod_names: PackedStringArray = PackedStringArray()
	for m: String in modifiers:
		mod_names.append(_modifier_label(m))

	var trig_text: String = ", ".join(trig_names) if not trig_names.is_empty() else "-"
	var mod_text: String = ", ".join(mod_names) if not mod_names.is_empty() else "-"
	return "%s  |  Tetik: %s  |  Dön: %s" % [core_name, trig_text, mod_text]


func _trigger_label(id: String) -> String:
	match id:
		"on_hit": return "Çarpınca"
		"on_bounce": return "Sekince"
		"on_kill": return "Ölünce"
		"on_expire": return "Süre Dolunca"
		_: return id


func _modifier_label(id: String) -> String:
	match id:
		"split": return "Bölün"
		"grow": return "Büyü"
		"pull": return "Çek"
		"explode": return "Patla"
		_: return id
