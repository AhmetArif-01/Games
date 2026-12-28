extends Marker3D

@export var normal_dusman: PackedScene
@export var zirhli_dusman: PackedScene
@export var uzak_dusman: PackedScene

func tetikle(faz):
	print("DESTEK SİSTEMİ: Faz ", faz, " için düşmanlar hazırlanıyor...")

	if faz == 3:
		spawn_et(normal_dusman, 3)

	elif faz == 4:
		spawn_et(normal_dusman, 2)
		spawn_et(zirhli_dusman, 2)
		spawn_et(uzak_dusman, 1)

func spawn_et(sahne, adet):
	if not sahne: return

	for i in range(adet):
		var yeni_dusman = sahne.instantiate()
		get_parent().add_child(yeni_dusman)

		var rastgele_konum = global_position + Vector3(randf_range(-2, 2), 0, randf_range(-2, 2))
		yeni_dusman.global_position = rastgele_konum

		if yeni_dusman.has_method("oyuncuyu_bul"):
			yeni_dusman.oyuncuyu_bul()
