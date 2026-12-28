extends Marker3D


@export var normal_dusman_sahnesi: PackedScene

func _ready():

	add_to_group("NormalSpawnGrubu")


func tetikle(adet: int):
	print(str(adet) + " tane normal düşman doğuyor...")


	var ana_sahne = get_tree().current_scene

	for i in range(adet):
		if normal_dusman_sahnesi == null:
			print("HATA: Spawner'a düşman sahnesi atanmamış!")
			return

		var dusman = normal_dusman_sahnesi.instantiate()


		ana_sahne.add_child(dusman)



		dusman.global_position = global_position


		await get_tree().create_timer(0.5).timeout
