class_name ElementRegistry
extends RefCounted

## Veri odaklı element, evrim ve genişletilebilir karışım kayıt defteri.
## Gelecekteki üst kademe karışımlar (ör. "electric+fire") yalnızca COMBINATIONS ve
## ELEMENTS tablolarına tek bir giriş eklenerek devreye alınabilir.

const BASE_ELEMENTS: Array[String] = ["fire", "water", "earth", "wind"]

const ELEMENTS: Dictionary = {
	"fire": {
		"id": "fire",
		"label": "Ateş",
		"trait": "Doğal patlama ve yüksek hasar",
		"effect": "explode",
		"color": Color(1.0, 0.42, 0.18),
		"accent": Color(1.0, 0.84, 0.38),
		"tiers": [
			{"name": "Ateş Topu", "damage_mult": 1.25, "speed": 470.0, "scale": 1.05, "pierce": 0, "aoe_radius": 68.0, "knockback": 0.0, "slow": 0.0},
			{"name": "Alev Işını", "damage_mult": 1.65, "speed": 620.0, "scale": 1.25, "pierce": 1, "aoe_radius": 92.0, "knockback": 0.0, "slow": 0.0},
			{"name": "Meteor", "damage_mult": 2.25, "speed": 430.0, "scale": 1.65, "pierce": 1, "aoe_radius": 135.0, "knockback": 24.0, "slow": 0.0}
		]
	},
	"water": {
		"id": "water",
		"label": "Su",
		"trait": "Hızlı akış ve geri itme",
		"effect": "flow",
		"color": Color(0.24, 0.78, 1.0),
		"accent": Color(0.82, 0.96, 1.0),
		"tiers": [
			{"name": "Su Damlası", "damage_mult": 1.0, "speed": 540.0, "scale": 1.0, "pierce": 0, "aoe_radius": 0.0, "knockback": 28.0, "slow": 0.0},
			{"name": "Dalga", "damage_mult": 1.35, "speed": 560.0, "scale": 1.35, "pierce": 2, "aoe_radius": 52.0, "knockback": 54.0, "slow": 0.0},
			{"name": "Tsunami", "damage_mult": 1.80, "speed": 520.0, "scale": 1.75, "pierce": 4, "aoe_radius": 96.0, "knockback": 88.0, "slow": 0.0}
		]
	},
	"earth": {
		"id": "earth",
		"label": "Toprak",
		"trait": "Ağır darbe ve sarsıntı (yavaşlatma)",
		"effect": "quake",
		"color": Color(0.76, 0.56, 0.34),
		"accent": Color(0.92, 0.80, 0.58),
		"tiers": [
			{"name": "Taş", "damage_mult": 1.35, "speed": 420.0, "scale": 1.15, "pierce": 0, "aoe_radius": 45.0, "knockback": 22.0, "slow": 0.35},
			{"name": "Dev Kaya", "damage_mult": 1.85, "speed": 390.0, "scale": 1.55, "pierce": 1, "aoe_radius": 84.0, "knockback": 42.0, "slow": 0.50},
			{"name": "Deprem", "damage_mult": 2.40, "speed": 360.0, "scale": 1.85, "pierce": 2, "aoe_radius": 140.0, "knockback": 60.0, "slow": 0.65}
		]
	},
	"wind": {
		"id": "wind",
		"label": "Rüzgâr",
		"trait": "Yüksek hız ve delip geçme",
		"effect": "pierce",
		"color": Color(0.42, 0.94, 0.72),
		"accent": Color(0.86, 1.0, 0.94),
		"tiers": [
			{"name": "Rüzgâr Bıçağı", "damage_mult": 0.95, "speed": 700.0, "scale": 1.05, "pierce": 2, "aoe_radius": 0.0, "knockback": 18.0, "slow": 0.0},
			{"name": "Hortum", "damage_mult": 1.30, "speed": 640.0, "scale": 1.38, "pierce": 4, "aoe_radius": 58.0, "knockback": 36.0, "slow": 0.0},
			{"name": "Fırtına", "damage_mult": 1.75, "speed": 680.0, "scale": 1.68, "pierce": 6, "aoe_radius": 92.0, "knockback": 52.0, "slow": 0.0}
		]
	},
	# --- Adım 5: 6 Karışım Elementi ---
	"ice": {
		"id": "ice",
		"label": "Buz",
		"trait": "Dondurur, donan düşman kırılır",
		"effect": "ice",
		"color": Color(0.56, 0.88, 1.0),
		"accent": Color(0.94, 0.99, 1.0),
		"tiers": [
			{"name": "Buz Oku", "damage_mult": 1.45, "speed": 590.0, "scale": 1.25, "pierce": 1, "aoe_radius": 64.0, "knockback": 0.0, "slow": 0.0},
			{"name": "Buz Mızrağı", "damage_mult": 1.95, "speed": 640.0, "scale": 1.50, "pierce": 2, "aoe_radius": 96.0, "knockback": 0.0, "slow": 0.0},
			{"name": "Buzul Patlaması", "damage_mult": 2.50, "speed": 610.0, "scale": 1.75, "pierce": 3, "aoe_radius": 132.0, "knockback": 0.0, "slow": 0.0}
		]
	},
	"electric": {
		"id": "electric",
		"label": "Elektrik",
		"trait": "Düşmanlar arası doğal sıçrar",
		"effect": "electric",
		"color": Color(1.0, 0.92, 0.28),
		"accent": Color(0.98, 1.0, 0.82),
		"tiers": [
			{"name": "Kıvılcım", "damage_mult": 1.35, "speed": 720.0, "scale": 1.15, "pierce": 0, "aoe_radius": 38.0, "knockback": 0.0, "slow": 0.0},
			{"name": "Yıldırım", "damage_mult": 1.80, "speed": 780.0, "scale": 1.35, "pierce": 0, "aoe_radius": 52.0, "knockback": 0.0, "slow": 0.0},
			{"name": "Fırtına Çağı", "damage_mult": 2.35, "speed": 820.0, "scale": 1.55, "pierce": 0, "aoe_radius": 72.0, "knockback": 0.0, "slow": 0.0}
		]
	},
	"lava": {
		"id": "lava",
		"label": "Lav",
		"trait": "Yakan göl bırakır (sürekli hasar)",
		"effect": "lava",
		"color": Color(0.98, 0.30, 0.12),
		"accent": Color(1.0, 0.72, 0.22),
		"tiers": [
			{"name": "Lav Topu", "damage_mult": 1.40, "speed": 430.0, "scale": 1.25, "pierce": 0, "aoe_radius": 76.0, "knockback": 0.0, "slow": 0.20},
			{"name": "Magma Akışı", "damage_mult": 1.85, "speed": 450.0, "scale": 1.48, "pierce": 0, "aoe_radius": 106.0, "knockback": 0.0, "slow": 0.25},
			{"name": "Yanardağ", "damage_mult": 2.40, "speed": 460.0, "scale": 1.72, "pierce": 0, "aoe_radius": 138.0, "knockback": 0.0, "slow": 0.30}
		]
	},
	"vortex": {
		"id": "vortex",
		"label": "Kaynar Girdap",
		"trait": "Düşmanları içine çeker ve yakar",
		"effect": "vortex",
		"color": Color(0.86, 0.44, 0.96),
		"accent": Color(1.0, 0.80, 0.96),
		"tiers": [
			{"name": "Buhar Girdabı", "damage_mult": 1.25, "speed": 480.0, "scale": 1.22, "pierce": 0, "aoe_radius": 105.0, "knockback": 0.0, "slow": 0.15},
			{"name": "Kaynar Girdap", "damage_mult": 1.70, "speed": 500.0, "scale": 1.45, "pierce": 0, "aoe_radius": 138.0, "knockback": 0.0, "slow": 0.20},
			{"name": "Maelstrom", "damage_mult": 2.25, "speed": 520.0, "scale": 1.68, "pierce": 0, "aoe_radius": 170.0, "knockback": 0.0, "slow": 0.25}
		]
	},
	"sand": {
		"id": "sand",
		"label": "Kum",
		"trait": "Kalıcı alan, zamanla hasar verir",
		"effect": "sand",
		"color": Color(0.92, 0.78, 0.42),
		"accent": Color(1.0, 0.92, 0.72),
		"tiers": [
			{"name": "Kum Dalgası", "damage_mult": 1.20, "speed": 500.0, "scale": 1.20, "pierce": 1, "aoe_radius": 92.0, "knockback": 0.0, "slow": 0.28},
			{"name": "Kum Fırtınası", "damage_mult": 1.65, "speed": 520.0, "scale": 1.45, "pierce": 1, "aoe_radius": 124.0, "knockback": 0.0, "slow": 0.35},
			{"name": "Çöl Gazabı", "damage_mult": 2.15, "speed": 540.0, "scale": 1.68, "pierce": 2, "aoe_radius": 158.0, "knockback": 0.0, "slow": 0.42}
		]
	},
	"vine": {
		"id": "vine",
		"label": "Sarmaşık",
		"trait": "Kök salar ve düşmanları sıkar",
		"effect": "vine",
		"color": Color(0.28, 0.80, 0.36),
		"accent": Color(0.76, 0.98, 0.62),
		"tiers": [
			{"name": "Sarmaşık", "damage_mult": 1.28, "speed": 490.0, "scale": 1.22, "pierce": 1, "aoe_radius": 84.0, "knockback": 0.0, "slow": 0.55},
			{"name": "Dikenli Sarmaşık", "damage_mult": 1.72, "speed": 510.0, "scale": 1.46, "pierce": 1, "aoe_radius": 116.0, "knockback": 0.0, "slow": 0.65},
			{"name": "Kadim Kökler", "damage_mult": 2.25, "speed": 530.0, "scale": 1.70, "pierce": 2, "aoe_radius": 148.0, "knockback": 0.0, "slow": 0.72}
		]
	}
}

## Genişletilebilir karışım tablosu: anahtar her zaman alfabetik sıralı "el1+el2".
## İleride "electric+fire" gibi 3. kademe hibritler doğrudan bu sözlüğe eklenebilir.
const COMBINATIONS: Dictionary = {
	"earth+fire": {"result": "lava", "label": "Lav", "trait": "Yakan göl bırakır"},
	"fire+wind": {"result": "electric", "label": "Elektrik", "trait": "Düşmanlar arası sıçrar"},
	"fire+water": {"result": "vortex", "label": "Kaynar Girdap", "trait": "Düşmanları içine çeker"},
	"earth+water": {"result": "vine", "label": "Sarmaşık", "trait": "Kök salar, sıkar"},
	"earth+wind": {"result": "sand", "label": "Kum", "trait": "Kalıcı alan, zamanla hasar"},
	"water+wind": {"result": "ice", "label": "Buz", "trait": "Dondurur, donan kırılır"}
}


static func get_element(element_id: String) -> Dictionary:
	return ELEMENTS.get(element_id, ELEMENTS["water"]) as Dictionary


static func get_tier_data(element_id: String, tier: int) -> Dictionary:
	var data: Dictionary = get_element(element_id)
	var tiers: Array = data.get("tiers", []) as Array
	if tiers.is_empty():
		return {"name": "Su Damlası", "damage_mult": 1.0, "speed": 520.0, "scale": 1.0, "pierce": 0, "aoe_radius": 0.0, "knockback": 0.0, "slow": 0.0}
	var idx: int = clampi(tier - 1, 0, tiers.size() - 1)
	return tiers[idx] as Dictionary


static func get_max_tier(element_id: String) -> int:
	var data: Dictionary = get_element(element_id)
	var tiers: Array = data.get("tiers", []) as Array
	return maxi(1, tiers.size())


static func get_spell_name(element_id: String, tier: int) -> String:
	return str(get_tier_data(element_id, tier).get("name", "Büyü"))


static func get_combination_key(element_a: String, element_b: String) -> String:
	var pair: Array[String] = [element_a, element_b]
	pair.sort()
	return "%s+%s" % [pair[0], pair[1]]


static func find_combination(element_a: String, element_b: String) -> Dictionary:
	var key: String = get_combination_key(element_a, element_b)
	if COMBINATIONS.has(key):
		return COMBINATIONS[key] as Dictionary
	return {}


static func get_combinations_for(element_id: String) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for key: String in COMBINATIONS.keys():
		var parts: PackedStringArray = key.split("+")
		if parts.size() != 2:
			continue
		var partner: String = ""
		if parts[0] == element_id:
			partner = parts[1]
		elif parts[1] == element_id:
			partner = parts[0]
		if partner != "":
			var info: Dictionary = (COMBINATIONS[key] as Dictionary).duplicate()
			info["partner"] = partner
			out.append(info)
	return out


static func has_next_evolution(element_id: String, tier: int) -> bool:
	return tier < get_max_tier(element_id)
