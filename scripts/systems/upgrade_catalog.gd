class_name UpgradeCatalog
extends RefCounted

## Adım 8:
## - Normal seviye atlama: RASTGELELİK YOK. Her zaman 4 temel element (Ateş, Su, Toprak, Rüzgâr)
##   + hazır Lv 2+ karışım butonları sunulur.
## - Elit / Boss ödülü: OP değiştiriciler (Bölün, Büyü, Ölünce, Süre Dolunca ve güçlü statlar)
##   yalnızca Elit/Boss kesilince 3 kart olarak çıkar.

static func get_element_choices(loadout: SpellLoadout) -> Array[Dictionary]:
	var choices: Array[Dictionary] = []
	if loadout == null:
		return choices

	for el_id: String in ElementRegistry.BASE_ELEMENTS:
		var el_data: Dictionary = ElementRegistry.get_element(el_id)
		var label: String = str(el_data.get("label", el_id))
		var color: Color = el_data.get("color", Color.WHITE) as Color
		var trait_text: String = str(el_data.get("trait", ""))

		# Oyuncuda bu elementten evrimleşebilen bir slot varsa → Evrim
		var evolve_idx: int = -1
		for i: int in range(loadout.slots.size()):
			var s: SpellSlot = loadout.slots[i]
			if s.element_id == el_id and s.can_evolve():
				evolve_idx = i
				break

		if evolve_idx != -1:
			var slot: SpellSlot = loadout.slots[evolve_idx]
			var next_tier: int = slot.tier + 1
			var next_name: String = ElementRegistry.get_spell_name(el_id, next_tier)
			choices.append({
				"id": "evolve_%d" % evolve_idx,
				"title": "%s\nLv %d → Lv %d" % [label, slot.tier, next_tier],
				"desc": "%s → %s\n%s" % [slot.get_spell_name(), next_name, trait_text],
				"tag": "Evrim",
				"color": color,
				"disabled": false
			})
		elif not loadout.has_element(el_id) and loadout.has_empty_slot():
			# Boş yuva varsa ve bu element yoksa → Yeni büyü
			choices.append({
				"id": "add_%s" % el_id,
				"title": "%s\n(Yeni Yuva)" % label,
				"desc": "%s\n%s" % [ElementRegistry.get_spell_name(el_id, 1), trait_text],
				"tag": "Yeni",
				"color": color,
				"disabled": false
			})
		elif loadout.has_element(el_id):
			choices.append({
				"id": "none",
				"title": "%s\n(Maks)" % label,
				"desc": "Bu element son\nseviyede",
				"tag": "Maks",
				"color": color,
				"disabled": true
			})
		else:
			choices.append({
				"id": "none",
				"title": "%s\n(Yuva Dolu)" % label,
				"desc": "Önce 2 elementi\nLv 2 yapıp karıştır",
				"tag": "Dolu",
				"color": color,
				"disabled": true
			})

	return choices


static func get_fusion_choices(loadout: SpellLoadout) -> Array[Dictionary]:
	var fusions: Array[Dictionary] = []
	if loadout == null:
		return fusions
	for fusion: Dictionary in loadout.get_available_fusions():
		var idx_a: int = int(fusion.get("idx_a", -1))
		var idx_b: int = int(fusion.get("idx_b", -1))
		var el_a_label: String = str(ElementRegistry.get_element(str(fusion.get("el_a", ""))).get("label", ""))
		var el_b_label: String = str(ElementRegistry.get_element(str(fusion.get("el_b", ""))).get("label", ""))
		var result_id: String = str(fusion.get("result", ""))
		var result_data: Dictionary = ElementRegistry.get_element(result_id)
		var result_label: String = str(fusion.get("label", result_id))
		var trait_text: String = str(fusion.get("trait", result_data.get("trait", "")))
		fusions.append({
			"id": "fuse_%d_%d" % [idx_a, idx_b],
			"title": "KARIŞTIR: %s + %s → %s" % [el_a_label, el_b_label, result_label],
			"desc": "%s  (1 yuva boşalır!)" % trait_text,
			"tag": "KARIŞIM",
			"color": result_data.get("color", Color(1.0, 0.85, 0.25)) as Color,
			"disabled": false
		})
	return fusions


static func pick_boss_reward_options(loadout: SpellLoadout, count: int = 3) -> Array[Dictionary]:
	var pool: Array[Dictionary] = []
	if loadout != null:
		if not loadout.has_modifier("split"):
			pool.append({
				"id": "mod_split",
				"title": "Bölün",
				"desc": "Büyüler çarpınca\n2 parçaya ayrılır",
				"tag": "OP Rün",
				"color": Color(0.32, 0.86, 0.96)
			})
		if not loadout.has_modifier("grow"):
			pool.append({
				"id": "mod_grow",
				"title": "Büyü",
				"desc": "Boyut ve alan büyür,\nhasar +%25 artar",
				"tag": "OP Rün",
				"color": Color(0.45, 0.90, 0.45)
			})
		if not loadout.has_trigger("on_kill"):
			pool.append({
				"id": "trig_on_kill",
				"title": "Düşman Ölünce",
				"desc": "Düşman ölünce ekstra\nbir mermi fırlar",
				"tag": "OP Tetik",
				"color": Color(0.98, 0.66, 0.28)
			})
		if not loadout.has_trigger("on_expire"):
			pool.append({
				"id": "trig_on_expire",
				"title": "Süre Dolunca",
				"desc": "Büyü sönünce etkisini\ntekrar tetikler",
				"tag": "OP Tetik",
				"color": Color(0.88, 0.72, 0.36)
			})

	pool.append({
		"id": "cast_speed",
		"title": "Hızlı Akış",
		"desc": "Tüm büyüler +%22\ndaha hızlı atılır",
		"tag": "Elit Güç",
		"color": Color(0.24, 0.72, 0.96)
	})
	pool.append({
		"id": "damage",
		"title": "Güçlü Öz",
		"desc": "Tüm büyülerin temel\nhasarı +8 artar",
		"tag": "Elit Güç",
		"color": Color(0.95, 0.44, 0.34)
	})
	pool.append({
		"id": "move_speed",
		"title": "Çevik Adım",
		"desc": "Yürüme hızı\n+45 artar",
		"tag": "Elit Güç",
		"color": Color(0.32, 0.88, 0.62)
	})
	pool.append({
		"id": "heal",
		"title": "Can İksiri",
		"desc": "Anında +40 can\nyeniler",
		"tag": "Şifa",
		"color": Color(0.96, 0.56, 0.68)
	})

	pool.shuffle()
	var picked: Array[Dictionary] = []
	var limit: int = mini(count, pool.size())
	for i: int in range(limit):
		picked.append(pool[i])
	return picked
