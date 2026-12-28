extends Node3D


@onready var kapi_govdesi = $Oda_0_Dis / Kapi_Fiziksel
@onready var diyalog_yazisi = $DiyalogSistemi / Label

var kapali_y: float
var acik_y: float

func _ready():
	if diyalog_yazisi: diyalog_yazisi.hide()


	if kapi_govdesi:
		kapali_y = kapi_govdesi.position.y
		acik_y = kapali_y - 3.5


	var kamera = get_viewport().get_camera_3d()
	if kamera and kamera.attributes:
		kamera.attributes.exposure_multiplier = 0.0
		var player = kamera.get_parent()

		if player is CharacterBody3D:
			player.set_physics_process(false)
			player.set_process_unhandled_input(false)


		await get_tree().create_timer(1.0).timeout
		diyalog_goster("Burası da neresi? Bir şeyler eksik gibi hatırlayamıyorum...", 2.5)
		await get_tree().create_timer(3.0).timeout
		diyalog_goster("Çipim parazitleniyor... Depoda bunu çözen bir şey var mı acaba?", 3.5)
		await get_tree().create_timer(5.0).timeout
		diyalog_goster("Sanırım depo sağ taraftaydı", 2)

		var uyanis_tween = create_tween()
		uyanis_tween.tween_property(kamera.attributes, "exposure_multiplier", 1.0, 2.0).set_trans(Tween.TRANS_SINE)

		uyanis_tween.finished.connect( func():
			if is_instance_valid(player):
				player.set_physics_process(true)
				player.set_process_unhandled_input(true)
		)


func diyalog_goster(metin: String, sure: float, renk: Color = Color.WHITE):
	if diyalog_yazisi:
		diyalog_yazisi.text = metin
		diyalog_yazisi.add_theme_color_override("font_color", renk)
		diyalog_yazisi.show()
		await get_tree().create_timer(sure).timeout
		diyalog_yazisi.hide()


func _on_mboss_tetikleyici_body_entered(body):
	if body.is_in_group("Oyuncu"):
		diyalog_goster("MBOSS: Aferin buraya kadar gelebildin teneke parçası... Şimdi ecelinle tanışmaya hazır ol!!!", 6.0, Color.RED)
		if has_node("MBOSS_ODA/MBOSSSesEfekti"):
			$MBOSS_ODA / MBOSSSesEfekti.play()
			print("SİSTEM: MBOSS konuşma sesi çalınıyor.")

		var tetikleyici = get_node_or_null("MBOSSTetikleyici")
		if tetikleyici:
			tetikleyici.queue_free()

func _on_area_3d_body_entered(body):
	if body is CharacterBody3D:

		if get_node_or_null("Depo/Area3D") and get_node("Depo/Area3D").overlaps_body(body):
			diyalog_goster("Çipimi düzeltecek bir şey...", 2.0)
			await get_tree().create_timer(3).timeout
			diyalog_goster("Şu beyazımsı duvar da ne?", 3.0)
			get_node("Depo/Area3D").queue_free()
		else:
			kapi_hareket(acik_y)

func _on_area_3d_body_exited(body):
	if body is CharacterBody3D:
		kapi_hareket(kapali_y)

func kapi_hareket(hedef_y: float):
	if not kapi_govdesi: return
	var tween = create_tween()
	var yeni_pos = kapi_govdesi.position
	yeni_pos.y = hedef_y
	tween.tween_property(kapi_govdesi, "position", yeni_pos, 0.8).set_trans(Tween.TRANS_SINE)
