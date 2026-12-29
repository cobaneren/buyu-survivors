class_name SpellDefinition
extends Resource

enum DeliveryType {
	PROJECTILE,
	ZONE,
	SKY_STRIKE,
	ORBIT,
	CHAIN,
}

@export var element_id: StringName = &"water"
@export var display_name: String = "Su"
@export var delivery_type: DeliveryType = DeliveryType.PROJECTILE
@export var color: Color = Color(0.18, 0.72, 1.0, 1.0)
@export var glow_color: Color = Color(0.55, 0.9, 1.0, 0.35)
@export var damage: float = 14.0
@export var cooldown: float = 0.55
@export var speed: float = 14.0
@export var radius: float = 0.55
@export var knockback: float = 4.2
@export var cc_slow: float = 0.25
@export var cc_duration: float = 1.6
@export var pierce: int = 1
@export var projectile_count: int = 1
@export var spread_deg: float = 12.0


static func create_default_elements() -> Dictionary:
	var fire := SpellDefinition.new()
	fire.element_id = &"fire"
	fire.display_name = "Ateş"
	fire.delivery_type = DeliveryType.SKY_STRIKE
	fire.color = Color(1.0, 0.42, 0.14, 1.0)
	fire.glow_color = Color(1.0, 0.65, 0.2, 0.35)
	fire.damage = 22.0
	fire.cooldown = 0.9
	fire.speed = 11.5
	fire.radius = 1.05
	fire.knockback = 5.8
	fire.cc_slow = 0.0
	fire.cc_duration = 1.8
	fire.pierce = 99
	fire.projectile_count = 1

	var water := SpellDefinition.new()
	water.element_id = &"water"
	water.display_name = "Su"
	water.delivery_type = DeliveryType.PROJECTILE
	water.color = Color(0.16, 0.78, 1.0, 1.0)
	water.glow_color = Color(0.45, 0.92, 1.0, 0.34)
	water.damage = 13.0
	water.cooldown = 0.48
	water.speed = 15.0
	water.radius = 0.58
	water.knockback = 4.8
	water.cc_slow = 0.35
	water.cc_duration = 2.0
	water.pierce = 2
	water.projectile_count = 1

	var earth := SpellDefinition.new()
	earth.element_id = &"earth"
	earth.display_name = "Toprak"
	earth.delivery_type = DeliveryType.ZONE
	earth.color = Color(0.95, 0.72, 0.22, 1.0)
	earth.glow_color = Color(1.0, 0.85, 0.4, 0.3)
	earth.damage = 18.0
	earth.cooldown = 0.82
	earth.speed = 10.0
	earth.radius = 1.15
	earth.knockback = 7.2
	earth.cc_slow = 0.48
	earth.cc_duration = 1.8
	earth.pierce = 99
	earth.projectile_count = 1

	var wind := SpellDefinition.new()
	wind.element_id = &"wind"
	wind.display_name = "Rüzgar"
	wind.delivery_type = DeliveryType.CHAIN
	wind.color = Color(0.28, 0.95, 0.58, 1.0)
	wind.glow_color = Color(0.6, 1.0, 0.76, 0.32)
	wind.damage = 10.0
	wind.cooldown = 0.42
	wind.speed = 18.0
	wind.radius = 0.5
	wind.knockback = 6.2
	wind.cc_slow = 0.15
	wind.cc_duration = 0.9
	wind.pierce = 3
	wind.projectile_count = 3
	wind.spread_deg = 16.0

	return {
		&"fire": fire,
		&"water": water,
		&"earth": earth,
		&"wind": wind,
	}
