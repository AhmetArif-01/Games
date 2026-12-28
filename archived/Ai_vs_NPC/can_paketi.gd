extends Area3D

@export var can_miktari: float = 25.0

func _ready():

	if not body_entered.is_connected(_on_body_entered):
		body_entered.connect(_on_body_entered)

	await get_tree().process_frame
	yere_konumlandir()

func yere_konumlandir():

	force_update_transform()

	var space_state = get_world_3d().direct_space_state

	var baslangic = global_position + Vector3(0, 2, 0)
	var bitis = global_position + Vector3(0, -5, 0)

	var sorgu = PhysicsRayQueryParameters3D.create(baslangic, bitis, 1)
	sorgu.exclude = [get_rid()]

	var sonuc = space_state.intersect_ray(sorgu)

	if sonuc:
		global_position = sonuc.position + Vector3(0, 0.3, 0)
	else:
		pass

func _process(delta):

	rotate_y(deg_to_rad(90) * delta)

func _on_body_entered(body):
	if body.is_in_group("Oyuncu"):
		if body.has_method("can_ekle"):
			body.can_ekle(can_miktari)
		else:
			if "su_anki_can" in body:
				body.su_anki_can = clamp(body.su_anki_can + can_miktari, 0, body.max_can)
				if body.has_method("_barlari_guncelle"):
					body._barlari_guncelle()

		queue_free()
