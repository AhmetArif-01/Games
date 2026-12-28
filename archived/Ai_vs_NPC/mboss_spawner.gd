extends Marker3D

@export var boss_sahnesi: PackedScene

func tetikle():
	if boss_sahnesi:
		var boss = boss_sahnesi.instantiate()
		get_tree().current_scene.add_child(boss)

		boss.global_transform = global_transform

		print("SİSTEM: MBOSS başarıyla spawn edildi!")
		queue_free()
