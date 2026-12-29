class_name UpgradeCatalog
extends RefCounted

## Seviye atlayınca sunulacak 3 parçadan 1 seçimi için yükseltme kataloğu (Seçenek A).
## - Wiki bağımlılığına son: Evrim kartlarında bir sonraki form ve etkisi açıkça yazar.
## - Sekme / Çekme / Patlama genel kart değil, ilgili elementlerin doğal özelliğidir.

static func get_all_options(recipe: SpellRecipe = null) -> Array[Dictionary]:
	var options: Array[Dictionary] = [
		{
			"id": "cast_speed",
			"title": "Hızlı Akış",
			"desc": "Atış hızı\n+%18 artar",
			"tag": "İstatistik",
			"color": Color(0.24, 0.72, 0.96)
		},
		{
			"id": "damage",
			"title": "Güçlü Öz",
			"desc": "Temel hasar\n+6 artar",
			"tag": "İstatistik",
			"color": Color(0.95, 0.44, 0.34)
		},
		{
			"id": "move_speed",
			"title": "Çevik Adım",
			"desc": "Yürüme hızı\n+35 artar",
			"tag": "Hareket",
			"color": Color(0.32, 0.88, 0.62)
		},
		{
			"id": "heal",
			"title": "Can İksiri",
			"desc": "Anında +30 can\nyeniler",
			"tag": "Şifa",
			"color": Color(0.96, 0.56, 0.68)
		}
	]

	# Mevcut elementin bir sonraki evrimi varsa açık tarif önizlemesiyle ekle
	if recipe != null and ElementRegistry.has_next_evolution(recipe.element_id, recipe.element_tier):
		var el_data: Dictionary = recipe.get_element_data()
		var cur_name: String = recipe.get_spell_name()
		var next_tier: int = recipe.element_tier + 1
		var next_name: String = ElementRegistry.get_spell_name(recipe.element_id, next_tier)
		options.append({
			"id": "evolve_current",
			"title": "%s → %s" % [cur_name, next_name],
			"desc": "Evrim Lv %d\n%s" % [next_tier, str(el_data.get("trait", ""))],
			"tag": "Evrim (%s)" % str(el_data.get("label", "")),
			"color": el_data.get("color", Color(0.98, 0.82, 0.28)) as Color
		})

	# Genel Tetikleyiciler ("Ne zaman çalışsın?")
	if recipe == null or not recipe.has_trigger("on_kill"):
		options.append({
			"id": "trig_on_kill",
			"title": "Düşman Ölünce",
			"desc": "Düşman ölünce yeni\nbir mermi ateşlenir",
			"tag": "Tetikleyici",
			"color": Color(0.98, 0.66, 0.28)
		})
	if recipe == null or not recipe.has_trigger("on_expire"):
		options.append({
			"id": "trig_on_expire",
			"title": "Süre Dolunca",
			"desc": "Mermi sönünce alan ve\nşekil etkisini tetikler",
			"tag": "Tetikleyici",
			"color": Color(0.86, 0.72, 0.38)
		})

	# Genel Şekil Dönüştürücüler ("Nasıl çoğalsın / büyüsün?")
	if recipe == null or not recipe.has_modifier("split"):
		options.append({
			"id": "mod_split",
			"title": "Bölün",
			"desc": "Tetiklenince 2 küçük\nparçaya ayrılır",
			"tag": "Şekil",
			"color": Color(0.32, 0.86, 0.96)
		})
	if recipe == null or not recipe.has_modifier("grow"):
		options.append({
			"id": "mod_grow",
			"title": "Büyü",
			"desc": "Boyut/alan büyür,\nhasar +%30 artar",
			"tag": "Şekil",
			"color": Color(0.45, 0.90, 0.45)
		})

	return options


static func pick_random_options(count: int = 3, recipe: SpellRecipe = null) -> Array[Dictionary]:
	var pool: Array[Dictionary] = get_all_options(recipe)
	pool.shuffle()
	var picked: Array[Dictionary] = []
	var limit: int = mini(count, pool.size())
	for i: int in range(limit):
		picked.append(pool[i])
	return picked
