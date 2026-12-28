extends Node3D

@export var dusman_sahnesi: PackedScene
@export var toplam_limit: int = 10
@export var dogum_kotasi: int = 10

static var toplam_uretilen: int = 0
static var su_an_doguruluyor: bool = false

@export var kontrol_suresi: float = 1.0
var timer: Timer

func _ready():

	if get_tree().get_nodes_in_group("Spawnerlar").size() == 0:
		toplam_uretilen = 0
		su_an_doguruluyor = false

	add_to_group("Spawnerlar")

	await get_tree().create_timer(randf_range(0.1, 0.5)).timeout

	timer = Timer.new()
	add_child(timer)
	timer.wait_time = kontrol_suresi
	timer.timeout.connect(_dusman_kontrol_et)
	timer.start()

func _dusman_kontrol_et():

	if toplam_uretilen >= dogum_kotasi:
		if timer:
			timer.stop()

	if su_an_doguruluyor: return


	var sahadaki_sayi = get_tree().get_nodes_in_group("Dusmanlar").size()

	if sahadaki_sayi < toplam_limit and dusman_sahnesi:
		su_an_doguruluyor = true

		var yeni_dusman = dusman_sahnesi.instantiate()
		toplam_uretilen += 1



		yeni_dusman.visible = false
		get_tree().current_scene.add_child.call_deferred(yeni_dusman)

		( func():
			if is_instance_valid(yeni_dusman):
				yeni_dusman.global_position = global_position
				yeni_dusman.global_position.x += randf_range(-1.5, 1.5)
				yeni_dusman.global_position.z += randf_range(-1.5, 1.5)
				yeni_dusman.visible = true
			su_an_doguruluyor = false
		).call_deferred()
