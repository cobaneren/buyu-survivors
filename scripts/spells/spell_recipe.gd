class_name SpellRecipe
extends RefCounted

## Büyü bileşimi (Seçenek A):
##   Çekirdek Element (doğal efekt) + Tetikleyici (ne zaman?) + Şekil Dönüştürücü (nasıl?)
## Zincir kuralı: Bir büyü zinciri en fazla MAX_CHAIN_TRIGGERS (6) kez tetiklenebilir.

const MAX_CHAIN_TRIGGERS: int = 6

var element_id: String = "water"
var element_tier: int = 1
var element_tags: Array[String] = ["water"]
var triggers: Array[String] = ["on_hit"]
var modifiers: Array[String] = []
var rerolls: int = 2


func reset(starting_element: String = "water") -> void:
	element_id = starting_element if ElementRegistry.ELEMENTS.has(starting_element) else "water"
	element_tier = 1
	element_tags = [element_id]
	triggers = ["on_hit"]
	modifiers = []
	rerolls = 2


func evolve_current() -> bool:
	if not ElementRegistry.has_next_evolution(element_id, element_tier):
		return false
	element_tier += 1
	return true


func fuse_with(partner_id: String) -> bool:
	var combo: Dictionary = ElementRegistry.find_combination(element_id, partner_id)
	if combo.is_empty():
		return false
	var result_id: String = str(combo.get("result", ""))
	if result_id == "" or not ElementRegistry.ELEMENTS.has(result_id):
		return false
	if not element_tags.has(partner_id):
		element_tags.append(partner_id)
	element_id = result_id
	element_tier = 1
	return true


func get_spell_name() -> String:
	return ElementRegistry.get_spell_name(element_id, element_tier)


func get_element_data() -> Dictionary:
	return ElementRegistry.get_element(element_id)


func get_tier_data() -> Dictionary:
	return ElementRegistry.get_tier_data(element_id, element_tier)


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


func consume_reroll() -> bool:
	if rerolls <= 0:
		return false
	rerolls -= 1
	return true


func add_reroll(amount: int = 1) -> void:
	rerolls += maxi(0, amount)


func get_summary_text() -> String:
	var spell_label: String = "%s (Lv %d)" % [get_spell_name(), element_tier]
	var trig_names: PackedStringArray = PackedStringArray()
	for t: String in triggers:
		trig_names.append(_trigger_label(t))

	var mod_names: PackedStringArray = PackedStringArray()
	for m: String in modifiers:
		mod_names.append(_modifier_label(m))

	var trig_text: String = ", ".join(trig_names) if not trig_names.is_empty() else "-"
	var mod_text: String = ", ".join(mod_names) if not mod_names.is_empty() else "-"
	return "%s  |  Tetik: %s  |  Şekil: %s" % [spell_label, trig_text, mod_text]


func _trigger_label(id: String) -> String:
	match id:
		"on_hit": return "Çarpınca"
		"on_kill": return "Ölünce"
		"on_expire": return "Süre Dolunca"
		_: return id


func _modifier_label(id: String) -> String:
	match id:
		"split": return "Bölün"
		"grow": return "Büyü"
		_: return id
