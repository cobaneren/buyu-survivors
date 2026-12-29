class_name SpellSlot25D
extends RefCounted

## Independent auto-casting spell slot for the 2.5D survivors loop.

var element_id: StringName
var definition: SpellDefinition
var level: int = 1
var cooldown_left: float = 0.25


func _init(id: StringName, def: SpellDefinition, start_level: int = 1) -> void:
	element_id = id
	definition = def
	level = start_level
	cooldown_left = 0.15


func upgrade() -> void:
	level += 1
	definition.damage += 4.5
	definition.radius = minf(2.6, definition.radius + 0.14)
	definition.cooldown = maxf(0.24, definition.cooldown * 0.90)
	match element_id:
		&"water":
			if level % 2 == 0:
				definition.projectile_count = mini(5, definition.projectile_count + 1)
			definition.pierce = mini(6, 2 + int(level / 2))
		&"wind":
			if level % 2 == 0:
				definition.projectile_count = mini(7, definition.projectile_count + 1)
		&"fire":
			definition.radius = minf(2.9, definition.radius + 0.12)
		&"earth":
			definition.knockback = minf(12.0, definition.knockback + 0.8)
			definition.cc_slow = minf(0.75, definition.cc_slow + 0.05)


func get_upgrade_preview() -> String:
	match element_id:
		&"water":
			if (level + 1) % 2 == 0:
				return "+Hasar • +1 Damla • +Delme"
			return "+Hasar • Daha Hızlı"
		&"wind":
			if (level + 1) % 2 == 0:
				return "+Hasar • +1 Bıçak • +İtme"
			return "+Hasar • Daha Hızlı"
		&"fire":
			return "+Hasar • +Patlama Alanı"
		&"earth":
			return "+Hasar • +Sarsıntı & Yavaşlatma"
		_:
			return "+Hasar • Daha Hızlı"


func get_cooldown_ratio() -> float:
	if definition == null or definition.cooldown <= 0.01:
		return 0.0
	return clampf(cooldown_left / definition.cooldown, 0.0, 1.0)
