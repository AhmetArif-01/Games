extends CharacterBody3D


var can_paketi_sahnesi = preload("res://can_paketi.tscn")


@export var can: float = 100.0
@export var hiz: float = 5.0
@export var ates_hizi: float = 1.5
@export var ates_mesafesi: float = 10.0
@export var gorus_mesafesi: float = 75.0
@export var hasar_miktari: float = 10.0


@onready var nav_agent = $NavigationAgent3D
@onready var ates_timer = $AtesTimer


@onready var sahne_1 = get_node_or_null("Sketchfab_Scene")
@onready var sahne_2 = get_node_or_null("Sketchfab_Scene2")


var lazer_gorseli = null
var ates_sesi = null

var oyuncu = null
var su_an_ates_ediyor = false

func _ready():
	add_to_group("Dusmanlar")


	await get_tree().physics_frame

	oyuncu = get_tree().get_first_node_in_group("Oyuncu")


	nav_agent.path_desired_distance = 0.5
	nav_agent.target_desired_distance = 0.5

	if sahne_2:
		lazer_gorseli = sahne_2.get_node_or_null("DusmanLazer")
		ates_sesi = sahne_2.get_node_or_null("DusmanAtesSesi")


	if ates_timer:
		ates_timer.wait_time = ates_hizi
		if not ates_timer.timeout.is_connected(_on_ates_timer_timeout):
			ates_timer.timeout.connect(_on_ates_timer_timeout)
		ates_timer.start()

func _physics_process(delta):
	if not is_instance_valid(oyuncu): return


	if not is_on_floor():
		velocity += get_gravity() * delta
	else:
		velocity.y = 0

	var mesafe = global_position.distance_to(oyuncu.global_position)


	if mesafe < gorus_mesafesi:
		var hedef_bakis = Vector3(oyuncu.global_position.x, global_position.y, oyuncu.global_position.z)
		if global_position.distance_to(hedef_bakis) > 0.1:
			look_at(hedef_bakis, Vector3.UP)


		nav_agent.target_position = oyuncu.global_position

		if mesafe > ates_mesafesi:

			var sonraki_nokta = nav_agent.get_next_path_position()
			var yon = (sonraki_nokta - global_position).normalized()

			velocity.x = yon.x * hiz
			velocity.z = yon.z * hiz
		else:

			velocity.x = move_toward(velocity.x, 0, hiz)
			velocity.z = move_toward(velocity.z, 0, hiz)

	move_and_slide()


func oyuncuyu_goruyor_mu() -> bool:
	if not is_instance_valid(oyuncu): return false

	var space_state = get_world_3d().direct_space_state
	var baslangic = global_position + Vector3(0, 1.5, 0)
	var bitis = oyuncu.global_position + Vector3(0, 1.0, 0)

	var sorgu = PhysicsRayQueryParameters3D.create(baslangic, bitis, 1, [self])
	var sonuc = space_state.intersect_ray(sorgu)

	return sonuc and sonuc.collider.is_in_group("Oyuncu")

func _on_ates_timer_timeout():
	if not is_instance_valid(oyuncu): return
	var mesafe = global_position.distance_to(oyuncu.global_position)


	if mesafe <= ates_mesafesi and oyuncuyu_goruyor_mu():
		if ates_sesi: ates_sesi.play()
		if lazer_gorseli:
			lazer_gorseli.show()

			get_tree().create_timer(0.05).timeout.connect( func():
				if is_instance_valid(lazer_gorseli): lazer_gorseli.hide()
			)


		if oyuncu.has_method("hasar_al"):
			oyuncu.hasar_al(hasar_miktari)

func hasar_al(miktar: float):
	can -= miktar
	if can <= 0:
		ol()

func ol():

	if randf() < 0.25:
		var yeni_paket = can_paketi_sahnesi.instantiate()
		get_tree().current_scene.add_child(yeni_paket)
		yeni_paket.global_position = global_position + Vector3(0, 0.5, 0)

	queue_free()
