class_name SpellSlot
extends RefCounted

## Tek bir büyü slotu (toplam en fazla 4 slot, aksesuar slotu yok).

var element_id: String = "water"
var tier: int = 1
var cast_timer: float = 0.25


func _init(p_element_id: String = "water", p_tier: int = 1) -> void:
	element_id = p_element_id if ElementRegistry.ELEMENTS.has(p_element_id) else "water"
	tier = clampi(p_tier, 1, ElementRegistry.get_max_tier(element_id))
	cast_timer = 0.2


func get_element_data() -> Dictionary:
	return ElementRegistry.get_element(element_id)


func get_tier_data() -> Dictionary:
	return ElementRegistry.get_tier_data(element_id, tier)


func get_spell_name() -> String:
	return ElementRegistry.get_spell_name(element_id, tier)


func get_base_interval() -> float:
	match element_id:
		"wind", "electric":
			return 0.56
		"water", "ice":
			return 0.68
		"fire", "vortex":
			return 0.78
		"earth", "lava", "sand", "vine":
			return 0.90
		_:
			return 0.70


func can_evolve() -> bool:
	return ElementRegistry.has_next_evolution(element_id, tier)


func evolve() -> bool:
	if not can_evolve():
		return false
	tier += 1
	return true
