class_name UpgradeCatalog
extends RefCounted

## Seviye atlayınca sunulacak 3 parçadan 1 seçimi için yükseltme kataloğu.
## Adım 3'te buraya Çekirdek / Tetikleyici / Dönüştürücü parçaları eklenecek.

static func get_all_options() -> Array[Dictionary]:
	return [
		{
			"id": "cast_speed",
			"title": "Hızlı Akış",
			"desc": "Su damlası atış hızı\n+%18 artar",
			"tag": "Hız",
			"color": Color(0.24, 0.72, 0.96)
		},
		{
			"id": "damage",
			"title": "Keskin Damla",
			"desc": "Su damlası hasarı\n+6 artar",
			"tag": "Hasar",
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
			"id": "pickup_range",
			"title": "Çekim Halkası",
			"desc": "XP toplama menzili\n+50 artar",
			"tag": "Toplama",
			"color": Color(0.66, 0.48, 0.96)
		},
		{
			"id": "heal",
			"title": "Can İksiri",
			"desc": "Anında +30 can\nyeniler",
			"tag": "Şifa",
			"color": Color(0.96, 0.56, 0.68)
		},
		{
			"id": "max_hp",
			"title": "Can Havuzu",
			"desc": "Maks. can +20 artar\nve +20 iyileştirir",
			"tag": "Can",
			"color": Color(0.96, 0.76, 0.28)
		}
	]


static func pick_random_options(count: int = 3) -> Array[Dictionary]:
	var pool: Array[Dictionary] = get_all_options()
	pool.shuffle()
	var picked: Array[Dictionary] = []
	var limit: int = mini(count, pool.size())
	for i: int in range(limit):
		picked.append(pool[i])
	return picked
