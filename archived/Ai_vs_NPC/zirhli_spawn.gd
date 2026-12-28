extends Marker3D

@export var zirhli_sahnesi: PackedScene
@export var spawn_kapasitesi: int = 3

func _ready():
	add_to_group("ZirhliGrubu")

func tetikle(_bos_deger):
	print(name + " tetiklendi, " + str(spawn_kapasitesi) + " tane Zırhlı geliyor.")

	var ana_sahne = get_tree().current_scene

	for i in range(spawn_kapasitesi):
		if zirhli_sahnesi:
			var dusman = zirhli_sahnesi.instantiate()
			ana_sahne.add_child(dusman)



			var rastgele_ofset = Vector3(randf_range(-3.5, 3.5), 0, randf_range(-3.5, 3.5))
			dusman.global_position = global_position + rastgele_ofset


			await get_tree().create_timer(2.5).timeout
		else:
			print("HATA: Zırhlı sahnesi atanmamış!")
