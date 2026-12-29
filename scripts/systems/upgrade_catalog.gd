class_name UpgradeCatalog
extends RefCounted

## Seviye atlayınca sunulacak 3 parçadan 1 seçimi için yükseltme kataloğu.
## Adım 3: Tetikleyiciler (çarpınca, sekince, ölünce, süre dolunca) ve
## Dönüştürücüler (bölün, büyü, çek, patla) eklendi.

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
			"title": "Keskin Damla",
			"desc": "Hasar +6 artar",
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

	# Henüz seçilmemiş Tetikleyiciler
	if recipe == null or not recipe.has_trigger("on_bounce"):
		options.append({
			"id": "trig_on_bounce",
			"title": "Sekince",
			"desc": "Düşmana çarpınca\nyakındaki düşmana seker",
			"tag": "Tetikleyici",
			"color": Color(0.98, 0.82, 0.28)
		})
	if recipe == null or not recipe.has_trigger("on_kill"):
		options.append({
			"id": "trig_on_kill",
			"title": "Düşman Ölünce",
			"desc": "Düşman ölünce yeni\nbir damla ateşlenir",
			"tag": "Tetikleyici",
			"color": Color(0.98, 0.62, 0.24)
		})
	if recipe == null or not recipe.has_trigger("on_expire"):
		options.append({
			"id": "trig_on_expire",
			"title": "Süre Dolunca",
			"desc": "Damla sönünce etkileri\ntetikler",
			"tag": "Tetikleyici",
			"color": Color(0.86, 0.72, 0.38)
		})

	# Henüz seçilmemiş Dönüştürücüler
	if recipe == null or not recipe.has_modifier("split"):
		options.append({
			"id": "mod_split",
			"title": "Bölün",
			"desc": "Tetiklenince 2 küçük\ndamlaya bölünür",
			"tag": "Dönüştürücü",
			"color": Color(0.32, 0.86, 0.96)
		})
	if recipe == null or not recipe.has_modifier("grow"):
		options.append({
			"id": "mod_grow",
			"title": "Büyü",
			"desc": "Büyü boyutu ve alanı\nbüyür, hasar +%35",
			"tag": "Dönüştürücü",
			"color": Color(0.45, 0.90, 0.45)
		})
	if recipe == null or not recipe.has_modifier("pull"):
		options.append({
			"id": "mod_pull",
			"title": "Çek",
			"desc": "Tetiklenince düşmanları\nmerkeze çeker",
			"tag": "Dönüştürücü",
			"color": Color(0.68, 0.45, 1.0)
		})
	if recipe == null or not recipe.has_modifier("explode"):
		options.append({
			"id": "mod_explode",
			"title": "Patla",
			"desc": "Tetiklenince alan\nhasarı verir",
			"tag": "Dönüştürücü",
			"color": Color(1.0, 0.45, 0.25)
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
