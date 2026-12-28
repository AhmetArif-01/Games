extends CharacterBody3D


var can_paketi_sahnesi = preload("res://can_paketi.tscn")


@export var max_can: float = 1000.0
var su_anki_can: float = 1000.0
@export var hiz: float = 4.0
@export var ates_hizi: float = 1.8
@export var ates_mesafesi: float = 30.0
@export var gorus_mesafesi: float = 60.0
@export var hasar_miktari: float = 20.0


var diyalog_ses_yollari = [
	"res://Sesler/MBOSS_olum_1.mp3", 
	"res://Sesler/MBOSS_olum_2.mp3", 
	"res://Sesler/MBOSS_olum_3.mp3", 
	"res://Sesler/MBOSS_olum_4.mp3", 
	"res://Sesler/MBOSS_olum_5.mp3"
]


@onready var nav_agent = $NavigationAgent3D
@onready var ates_timer = $AtesTimer
@onready var kilic_timer = $KilicTimer
@onready var kilic_mesh = $Kilic
@onready var top_mesh = $Top
@onready var boss_can_bari = $BossHUD / BarKonteyner / BossCanBari
@onready var boss_hud_layer = $BossHUD
@onready var kilic_sesi = get_node_or_null("KilicSesi")
@onready var silah_sesi = get_node_or_null("SilahSesi")
@onready var boss_muzigi = get_node_or_null("BossMuzigi")
@onready var diyalog_ses_oynatici = $DiyalogSesOynatici

var oyuncu = null
var su_anki_faz = 1
var oldu_mu = false

func _ready():
	add_to_group("Dusmanlar")
	su_anki_can = max_can
	oyuncu = get_tree().get_first_node_in_group("Oyuncu")

	_can_bari_stili_ayarla()
	if boss_hud_layer: boss_hud_layer.hide()
	if boss_muzigi: boss_muzigi.play()

	if ates_timer:
		ates_timer.wait_time = ates_hizi
		if not ates_timer.timeout.is_connected(_on_ates_timer_timeout):
			ates_timer.timeout.connect(_on_ates_timer_timeout)

	if kilic_timer:
		kilic_timer.wait_time = 1.5
		kilic_timer.one_shot = true
		if not kilic_timer.timeout.is_connected(kilic_vurus_yap):
			kilic_timer.timeout.connect(kilic_vurus_yap)

	faz_ayarla(1)

func _physics_process(delta):
	if oldu_mu or not is_inside_tree() or not is_instance_valid(oyuncu): return

	if not is_on_floor(): velocity.y -= 20.0 * delta
	else: velocity.y = -0.1

	var mesafe_olcum = global_position.distance_to(oyuncu.global_position)
	var hedef_bakis = Vector3(oyuncu.global_position.x, global_position.y, oyuncu.global_position.z)
	if global_position.distance_to(hedef_bakis) > 0.1: look_at(hedef_bakis, Vector3.UP)

	if mesafe_olcum < gorus_mesafesi:
		if boss_hud_layer and not boss_hud_layer.visible: boss_hud_layer.show()
		nav_agent.target_position = oyuncu.global_position

		if mesafe_olcum > 4.5:
			var sonraki_nokta = nav_agent.get_next_path_position()
			var yon = (sonraki_nokta - global_position).normalized()
			velocity.x = yon.x * hiz
			velocity.z = yon.z * hiz
			if kilic_timer and not kilic_timer.is_stopped():
				kilic_timer.stop()
		else:
			velocity.x = 0;velocity.z = 0
			if kilic_timer and kilic_timer.is_stopped():
				kilic_timer.start()

		if su_anki_faz > 1:
			if mesafe_olcum <= ates_mesafesi:
				if ates_timer.is_stopped(): ates_timer.start()
			else:
				if not ates_timer.is_stopped(): ates_timer.stop()

	move_and_slide()


func oyuncuyu_goruyor_mu() -> bool:
	if not is_instance_valid(oyuncu): return false
	var space_state = get_world_3d().direct_space_state
	var query = PhysicsRayQueryParameters3D.create(global_position + Vector3(0, 2, 0), oyuncu.global_position + Vector3(0, 1, 0), 1, [self])
	var result = space_state.intersect_ray(query)
	return result and result.collider.is_in_group("Oyuncu")

func kilic_vurus_yap():
	if oldu_mu or not is_instance_valid(oyuncu): return
	if global_position.distance_to(oyuncu.global_position) <= 8.0 and oyuncuyu_goruyor_mu():
		if kilic_sesi: kilic_sesi.play()
		if oyuncu.has_method("hasar_al"): oyuncu.hasar_al(hasar_miktari + 15)

func _on_ates_timer_timeout():
	if oldu_mu or su_anki_faz == 1 or not is_instance_valid(oyuncu): return
	if oyuncuyu_goruyor_mu():
		if silah_sesi: silah_sesi.play()
		var lazer = get_node_or_null("Top/LazerCikisi/LazerGorseli")
		var cikis = get_node_or_null("Top/LazerCikisi")
		if lazer and cikis:
			lazer.show()
			var hedef = oyuncu.global_position + Vector3(0, 1.2, 0)
			lazer.look_at(hedef, Vector3.UP)
			var d = cikis.global_position.distance_to(hedef)
			lazer.scale = Vector3(5, 5, d)
			lazer.position.z = - d / 2.0
			get_tree().create_timer(0.15).timeout.connect( func(): if is_instance_valid(lazer): lazer.hide())
		if oyuncu.has_method("hasar_al"): oyuncu.hasar_al(hasar_miktari)

func hasar_al(miktar: float):
	if oldu_mu: return
	su_anki_can -= miktar
	if boss_can_bari: boss_can_bari.value = su_anki_can
	can_kontrol_et()
	if su_anki_can <= 0: ol()


func ol():
	if oldu_mu: return
	oldu_mu = true


	set_physics_process(false)
	if kilic_timer: kilic_timer.stop()
	if ates_timer: ates_timer.stop()
	if boss_muzigi: boss_muzigi.stop()
	if boss_hud_layer: boss_hud_layer.hide()


	for dusman in get_tree().get_nodes_in_group("Dusmanlar"):
		if dusman != self: dusman.queue_free()
	get_tree().call_group("MBossDestekGrubu", "queue_free")


	var diyalog = get_tree().root.find_child("DiyalogArayuzu", true, false)
	if diyalog:
		var replikler = [
			"MBOSS: Beni yendiğin için her şeyin bittiğini mi sanıyorsun.", 
			"MBOSS: Sen daha hiçbir şey bilmiyorsun!", 
			"MBOSS: Ben sadece bu ufak gezegende seni durdurmaya çalışan piyonlardan birisiyim", 
			"MBOSS: Senin sonunu ben getiremedim ama, elbet birisi senin sonunu getirecek.", 
			"MBOSS: TIPKI DİĞERLERİNE OLDUĞU GİBİ", 
			"OYUNCU: Diğerleri mi?"
		]

		for i in range(replikler.size()):
			diyalog.mesaj_goster(replikler[i])

			if i < diyalog_ses_yollari.size():
				var s = load(diyalog_ses_yollari[i])
				if s and diyalog_ses_oynatici:
					diyalog_ses_oynatici.stream = s
					diyalog_ses_oynatici.play()

					await get_tree().create_timer(s.get_length() + 0.5).timeout
				else:
					await get_tree().create_timer(3.0).timeout
			else:
				await get_tree().create_timer(3.0).timeout

		diyalog.gizle()


	for i in range(4):
		var p = can_paketi_sahnesi.instantiate()
		get_tree().current_scene.add_child(p)
		p.global_position = global_position + Vector3(randf_range(-2, 2), 1, randf_range(-2, 2))

	hide()
	await get_tree().create_timer(1.0).timeout
	get_tree().change_scene_to_file("res://bitis_ekrani.tscn")
	queue_free()

func can_kontrol_et():
	var yuzde = (su_anki_can / max_can) * 100
	if yuzde <= 25 and su_anki_faz < 4: faz_ayarla(4)
	elif yuzde <= 50 and su_anki_faz < 3: faz_ayarla(3)
	elif yuzde <= 75 and su_anki_faz < 2: faz_ayarla(2)

func faz_ayarla(yeni_faz):
	su_anki_faz = yeni_faz
	match su_anki_faz:
		1:
			if kilic_mesh: kilic_mesh.show()
			if top_mesh: top_mesh.hide()
		2:
			if kilic_mesh: kilic_mesh.show()
			if top_mesh: top_mesh.show()
			ates_mesafesi = 100
		3: get_tree().call_group("MBossDestekGrubu", "tetikle", 3)
		4: get_tree().call_group("MBossDestekGrubu", "tetikle", 4)

func _can_bari_stili_ayarla():
	if boss_can_bari:
		boss_can_bari.max_value = max_can
		boss_can_bari.value = max_can
		boss_can_bari.show_percentage = false
		var style_fill = StyleBoxFlat.new()
		style_fill.bg_color = Color(0.65, 0, 0)
		boss_can_bari.add_theme_stylebox_override("fill", style_fill)
		var style_bg = StyleBoxFlat.new()
		style_bg.bg_color = Color(0, 0, 0, 1)
		boss_can_bari.add_theme_stylebox_override("background", style_bg)
