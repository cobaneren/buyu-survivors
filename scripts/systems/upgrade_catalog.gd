class_name UpgradeCatalog
extends RefCounted

## Saf 4 Büyü Slotu için seviye atlama kataloğu (aksesuar slotu yok).
## Seçenekler:
##   1. Boş slot varsa: Yeni temel element büyüsü (add_<id>)
##   2. Var olan slot için: Evrim (evolve_<idx>: Lv 1 -> Lv 2 -> Lv 3)
##   3. İki uyumlu element İKİSİ DE Lv 2+ ise: Karışım (fuse_<idxA>_<idxB> -> 1 yuva boşalır!)
##   4. Yardımcı şekil/istatistik güçlendirmeleri.

static func get_all_options(loadout: SpellLoadout) -> Array[Dictionary]:
	var options: Array[Dictionary] = []
	if loadout == null:
		return options

	# 1. Karışım (EN YÜKSEK ÖNCELİK: iki slot da Lv 2+ olduğunda çıkar ve 1 yuva boşaltır!)
	for fusion: Dictionary in loadout.get_available_fusions():
		var idx_a: int = int(fusion.get("idx_a", -1))
		var idx_b: int = int(fusion.get("idx_b", -1))
		var el_a_label: String = str(ElementRegistry.get_element(str(fusion.get("el_a", ""))).get("label", ""))
		var el_b_label: String = str(ElementRegistry.get_element(str(fusion.get("el_b", ""))).get("label", ""))
		var result_id: String = str(fusion.get("result", ""))
		var result_data: Dictionary = ElementRegistry.get_element(result_id)
		var result_label: String = str(fusion.get("label", result_id))
		var trait_text: String = str(fusion.get("trait", result_data.get("trait", "")))
		options.append({
			"id": "fuse_%d_%d" % [idx_a, idx_b],
			"title": "%s + %s → %s" % [el_a_label, el_b_label, result_label],
			"desc": "2 yuva birleşir (1 yuva boşalır!)\n%s" % trait_text,
			"tag": "KARIŞIM!",
			"color": result_data.get("color", Color(1.0, 0.85, 0.25)) as Color
		})

	# 2. Mevcut slotları evrimleştir
	for i: int in range(loadout.slots.size()):
		var slot: SpellSlot = loadout.slots[i]
		if not slot.can_evolve():
			continue
		var el_data: Dictionary = slot.get_element_data()
		var cur_name: String = slot.get_spell_name()
		var next_tier: int = slot.tier + 1
		var next_name: String = ElementRegistry.get_spell_name(slot.element_id, next_tier)
		options.append({
			"id": "evolve_%d" % i,
			"title": "%s → %s" % [cur_name, next_name],
			"desc": "Yuva %d • Lv %d\n%s" % [i + 1, next_tier, str(el_data.get("trait", ""))],
			"tag": "Evrim (%s)" % str(el_data.get("label", "")),
			"color": el_data.get("color", Color(0.98, 0.82, 0.28)) as Color
		})

	# 3. Boş slot varsa yeni temel element büyüsü ekle
	if loadout.has_empty_slot():
		for el_id: String in ElementRegistry.BASE_ELEMENTS:
			if loadout.has_element(el_id):
				continue
			var el_data: Dictionary = ElementRegistry.get_element(el_id)
			options.append({
				"id": "add_%s" % el_id,
				"title": "Yeni: %s" % ElementRegistry.get_spell_name(el_id, 1),
				"desc": "%s (Yeni yuva)\n%s" % [str(el_data.get("label", el_id)), str(el_data.get("trait", ""))],
				"tag": "Yeni Büyü",
				"color": el_data.get("color", Color(0.35, 0.82, 1.0)) as Color
			})

	# 4. Yardımcı şekil / tetikleyici ve temel güçlendirmeler
	if not loadout.has_modifier("split"):
		options.append({
			"id": "mod_split",
			"title": "Bölün",
			"desc": "Büyüler çarpınca\n2 parçaya ayrılır",
			"tag": "Şekil",
			"color": Color(0.32, 0.86, 0.96)
		})
	if not loadout.has_modifier("grow"):
		options.append({
			"id": "mod_grow",
			"title": "Büyü",
			"desc": "Boyut ve alan büyür,\nhasar +%25 artar",
			"tag": "Şekil",
			"color": Color(0.45, 0.90, 0.45)
		})
	if not loadout.has_trigger("on_kill"):
		options.append({
			"id": "trig_on_kill",
			"title": "Düşman Ölünce",
			"desc": "Düşman ölünce ekstra\nbir mermi fırlar",
			"tag": "Tetik",
			"color": Color(0.98, 0.66, 0.28)
		})

	options.append({
		"id": "cast_speed",
		"title": "Hızlı Akış",
		"desc": "Tüm büyüler\n+%16 daha hızlı atılır",
		"tag": "Güçlendirme",
		"color": Color(0.24, 0.72, 0.96)
	})
	options.append({
		"id": "damage",
		"title": "Güçlü Öz",
		"desc": "Tüm büyülerin\ntemel hasarı +5",
		"tag": "Güçlendirme",
		"color": Color(0.95, 0.44, 0.34)
	})
	options.append({
		"id": "move_speed",
		"title": "Çevik Adım",
		"desc": "Yürüme hızı\n+35 artar",
		"tag": "Hareket",
		"color": Color(0.32, 0.88, 0.62)
	})
	options.append({
		"id": "heal",
		"title": "Can İksiri",
		"desc": "Anında +30 can\nyeniler",
		"tag": "Şifa",
		"color": Color(0.96, 0.56, 0.68)
	})

	return options


static func pick_random_options(count: int = 3, loadout: SpellLoadout = null) -> Array[Dictionary]:
	var pool: Array[Dictionary] = get_all_options(loadout)
	var picked: Array[Dictionary] = []

	# En az 1 karışım hazırsa ilk karta sabitle (oyuncu emeğinin ödülünü hemen görsün)
	var fusion_options: Array[Dictionary] = []
	var other_options: Array[Dictionary] = []
	for opt: Dictionary in pool:
		if str(opt.get("id", "")).begins_with("fuse_"):
			fusion_options.append(opt)
		else:
			other_options.append(opt)

	fusion_options.shuffle()
	other_options.shuffle()

	if not fusion_options.is_empty():
		picked.append(fusion_options[0])

	for opt: Dictionary in other_options:
		if picked.size() >= count:
			break
		picked.append(opt)

	return picked
