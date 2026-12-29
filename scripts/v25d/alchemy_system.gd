class_name AlchemySystem
extends RefCounted

const REACTION_COOLDOWN: float = 0.45

# Sorted pair key "a+b" -> reaction data
const REACTIONS: Dictionary = {
	"fire+water": {
		"id": &"steam",
		"name": "Buhar Patlaması",
		"color": Color(0.85, 0.94, 1.0, 0.95),
		"damage_mult": 1.35,
		"radius": 2.4,
		"knockback": 7.5,
		"slow": 0.45,
		"slow_duration": 1.4,
	},
	"fire+wind": {
		"id": &"storm_spark",
		"name": "Kıvılcım",
		"color": Color(1.0, 0.92, 0.25, 0.95),
		"damage_mult": 1.45,
		"radius": 2.0,
		"knockback": 4.0,
		"slow": 0.2,
		"slow_duration": 0.8,
	},
	"earth+fire": {
		"id": &"lava",
		"name": "Lav",
		"color": Color(1.0, 0.38, 0.08, 0.95),
		"damage_mult": 1.5,
		"radius": 2.2,
		"knockback": 5.0,
		"slow": 0.35,
		"slow_duration": 2.0,
	},
	"water+wind": {
		"id": &"ice",
		"name": "Buz",
		"color": Color(0.55, 0.95, 1.0, 0.95),
		"damage_mult": 1.25,
		"radius": 2.1,
		"knockback": 2.0,
		"slow": 0.78,
		"slow_duration": 1.9,
	},
	"earth+water": {
		"id": &"vine",
		"name": "Sarmaşık",
		"color": Color(0.32, 0.9, 0.36, 0.95),
		"damage_mult": 1.2,
		"radius": 2.2,
		"knockback": 1.5,
		"slow": 0.85,
		"slow_duration": 2.1,
	},
	"earth+wind": {
		"id": &"sand",
		"name": "Kum Fırtınası",
		"color": Color(0.95, 0.82, 0.42, 0.95),
		"damage_mult": 1.2,
		"radius": 2.6,
		"knockback": 6.5,
		"slow": 0.5,
		"slow_duration": 1.6,
	},
}


static func make_pair_key(a: StringName, b: StringName) -> String:
	var sa := String(a)
	var sb := String(b)
	return (sa + "+" + sb) if sa < sb else (sb + "+" + sa)


static func try_react(existing_tag: StringName, incoming_tag: StringName, target_cooldown_left: float) -> Dictionary:
	if target_cooldown_left > 0.0:
		return {}
	if existing_tag == &"" or incoming_tag == &"" or existing_tag == incoming_tag:
		return {}
	var key := make_pair_key(existing_tag, incoming_tag)
	if REACTIONS.has(key):
		return REACTIONS[key]
	return {}
