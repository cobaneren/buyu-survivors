class_name SpellLoadout
extends RefCounted

## Oyuncunun saf 4 Büyü Slotunu yönetir (aksesuar slotu yoktur).
## Karışım kuralı: İki uyumlu elementin İKİSİ DE Lv 2+ olduğunda birleşirler;
## sonuç 1 yeni element slotu (Lv 1) olur ve 1 slot tekrar boşalır.

const MAX_SLOTS: int = 4
const FUSION_MIN_TIER: int = 2
const MAX_CHAIN_TRIGGERS: int = 6

var slots: Array[SpellSlot] = []
var triggers: Array[String] = ["on_hit"]
var modifiers: Array[String] = []
var rerolls: int = 2


func reset(starting_element: String = "water") -> void:
	slots.clear()
	slots.append(SpellSlot.new(starting_element, 1))
	triggers = ["on_hit"]
	modifiers = []
	rerolls = 2


func has_empty_slot() -> bool:
	return slots.size() < MAX_SLOTS


func has_element(element_id: String) -> bool:
	for s: SpellSlot in slots:
		if s.element_id == element_id:
			return true
	return false


func add_spell(element_id: String) -> bool:
	if not has_empty_slot() or not ElementRegistry.ELEMENTS.has(element_id):
		return false
	var new_slot: SpellSlot = SpellSlot.new(element_id, 1)
	new_slot.cast_timer = 0.15
	slots.append(new_slot)
	return true


func evolve_slot(index: int) -> bool:
	if index < 0 or index >= slots.size():
		return false
	return slots[index].evolve()


func get_available_fusions() -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	var seen_keys: Array[String] = []
	for i: int in range(slots.size()):
		if slots[i].tier < FUSION_MIN_TIER:
			continue
		for j: int in range(i + 1, slots.size()):
			if slots[j].tier < FUSION_MIN_TIER:
				continue
			var combo: Dictionary = ElementRegistry.find_combination(slots[i].element_id, slots[j].element_id)
			if combo.is_empty():
				continue
			var key: String = ElementRegistry.get_combination_key(slots[i].element_id, slots[j].element_id)
			if seen_keys.has(key):
				continue
			seen_keys.append(key)
			var info: Dictionary = combo.duplicate()
			info["idx_a"] = i
			info["idx_b"] = j
			info["el_a"] = slots[i].element_id
			info["el_b"] = slots[j].element_id
			result.append(info)
	return result


func fuse_slots(idx_a: int, idx_b: int) -> bool:
	if idx_a == idx_b or idx_a < 0 or idx_b < 0 or idx_a >= slots.size() or idx_b >= slots.size():
		return false
	var a: SpellSlot = slots[idx_a]
	var b: SpellSlot = slots[idx_b]
	if a.tier < FUSION_MIN_TIER or b.tier < FUSION_MIN_TIER:
		return false
	var combo: Dictionary = ElementRegistry.find_combination(a.element_id, b.element_id)
	if combo.is_empty():
		return false
	var result_id: String = str(combo.get("result", ""))
	if result_id == "" or not ElementRegistry.ELEMENTS.has(result_id):
		return false

	var keep_idx: int = mini(idx_a, idx_b)
	var remove_idx: int = maxi(idx_a, idx_b)
	slots[keep_idx] = SpellSlot.new(result_id, 1)
	slots.remove_at(remove_idx)
	return true


func get_primary_color() -> Color:
	if slots.is_empty():
		return Color(0.35, 0.88, 1.0)
	return slots[0].get_element_data().get("color", Color(0.35, 0.88, 1.0)) as Color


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


func get_slot_texts() -> Array[String]:
	var out: Array[String] = []
	for i: int in range(MAX_SLOTS):
		if i < slots.size():
			var s: SpellSlot = slots[i]
			out.append("%s Lv%d" % [s.get_spell_name(), s.tier])
		else:
			out.append("Boş Yuva")
	return out
