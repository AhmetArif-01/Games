extends Marker3D

@export var uzakci_sahnesi: PackedScene
@export var spawn_kapasitesi: int = 2

func _ready():
	add_to_group("UzakciGrubu")

func tetikle(_bos_deger):
	print(name + " calisiyor, Uzakçı kapasitesi: " + str(spawn_kapasitesi))

	var ana_sahne = get_tree().current_scene

	for i in range(spawn_kapasitesi):
		if uzakci_sahnesi:
			var dusman = uzakci_sahnesi.instantiate()
			ana_sahne.add_child(dusman)


			var rastgele_ofset = Vector3(randf_range(-2.5, 2.5), 0, randf_range(-2.5, 2.5))
			dusman.global_position = global_position + rastgele_ofset

			await get_tree().create_timer(1.5).timeout
		else:
			print("HATA: Uzakçı sahnesi atanmamış!")
