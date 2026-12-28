extends CharacterBody3D


@export var normal_lazer_hasari: float = 25.0
@export var buyuk_lazer_hasari: float = 100.0
var fare_hassasiyeti: float = 0.002
var varsayilan_fov: float = 75.0
var tam_ekran: bool = true
@export var yercekimi_carpani: float = 3.5
var oyun_durdu = false
var rotasyon_x = 0
var ayarlar_yukleniyor = false
const AYAR_DOSYASI = "user://game_settings_v6.cfg"
var keycard_var: bool = false


func fullscreen_uygula():
	if tam_ekran:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	else:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)

		await get_tree().create_timer(0.05).timeout
		DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_BORDERLESS, false)

		DisplayServer.window_set_size(Vector2i(1280, 720))


var vurus_sahnesi = preload("res://VurusEfekti.tscn")
var game_over_sahnesi = preload("res://game_over.tscn")


@export var max_can: float = 200.0
var su_anki_can: float = 200.0
@export var max_beyin_yikama: float = 100.0
var su_anki_beyin_yikama: float = 0.0
var yenildi_mi: bool = false


@onready var gercek_silah_el = $Camera3D / RobotEl / GercekSilah
@onready var kamera = $Camera3D
@onready var robot_el = $Camera3D / RobotEl
@onready var beyaz_cubuk = $Camera3D / RobotEl / MeshInstance3D
@onready var lazer_gorseli = $Camera3D / RobotEl / GercekSilah / MermiCikisi / LazerGorseli
@onready var mermi_cikisi = $Camera3D / RobotEl / GercekSilah / MermiCikisi
@onready var menu = $Menu
@onready var ana_menu_paneli = $Menu / AnaMenu
@onready var ayarlar_menusu = $Menu / AyarlarMenusu
@onready var beyin_yikama_timer = get_node_or_null("BeyinYikamaTimer")
@onready var nisan_ray = $Camera3D / NisanRay
@onready var aim_ray = $Camera3D / AimRay
var kart_logosu: TextureRect = null
var hile_aktif: bool = false
var orijinal_hasar: float = 25.0


@onready var can_gostergesi = $HUD / Control / CanBari
@onready var beyin_yikama_gostergesi = $HUD / Control / BeyinYikamaBari
@onready var crosshair = $HUD / Control / Crosshair
@onready var hasar_efekti = $HUD / Control / HasarEfekti
@onready var ates_sesi = $Camera3D / AtesSesi
@onready var sarj_sesi = $Camera3D / SarjSesi


const SPEED = 5.0
const SPRINT_SPEED = 8.0
const JUMP_VELOCITY = 8.5


var sarj_suresi: float = 0.0
@export var max_sarj_suresi: float = 1.0
var sarj_oluyor: bool = false

func silah_al(nesne):
	print("SİSTEM: Silah başarıyla ele alındı!")
	nesne.queue_free()

	if beyaz_cubuk:
		beyaz_cubuk.hide()

	if gercek_silah_el:
		gercek_silah_el.show()
func logoyu_ac():
	var logo = find_child("KartLogosu", true, false)
	if logo:
		logo.show()
		print("SİSTEM: Oyuncu kendi derinliklerinde KartLogosu'nu buldu ve açtı!")
	else:
		printerr("HATA: Oyuncu kendi içindeki KartLogosu'nu bulamadı! Yolu kontrol et.")
func _ready():
	process_mode = PROCESS_MODE_ALWAYS
	add_to_group("Oyuncu")

	if nisan_ray:
		nisan_ray.add_exception(self)

	if beyin_yikama_timer:
		beyin_yikama_timer.wait_time = 5.0
		if not beyin_yikama_timer.timeout.is_connected(_on_beyin_yikama_timer_timeout):
			beyin_yikama_timer.timeout.connect(_on_beyin_yikama_timer_timeout)
		beyin_yikama_timer.start()

	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	if menu: menu.hide()
	if lazer_gorseli: lazer_gorseli.hide()

	if hasar_efekti:
		hasar_efekti.color.a = 0.0
		hasar_efekti.mouse_filter = Control.MOUSE_FILTER_IGNORE

	if get_node_or_null("HUD/Control"):
		$HUD / Control.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if crosshair: crosshair.mouse_filter = Control.MOUSE_FILTER_IGNORE

	ayarlar_yukleniyor = true
	ayarlari_yukle()
	_ayarlari_baslat()
	_barlari_guncelle()
	ayarlar_yukleniyor = false
	_yazilari_beyazlat()
	kart_logosu = get_tree().root.find_child("KartLogosu", true, false)
	if kart_logosu:
		kart_logosu.hide()
		print("Logoyu buldum knk, hazır bekliyor.")
	else:
		print("Logoyu hala bulamadım, ismini kontrol et!")

func _process(delta):
	if oyun_durdu: return

	if su_anki_beyin_yikama > 25.0:
		var etki_orani = (su_anki_beyin_yikama - 25.0) / (max_beyin_yikama - 25.0)
		var siddet = etki_orani * 0.15
		kamera.h_offset = randf_range( - siddet, siddet)
		kamera.v_offset = randf_range( - siddet, siddet)
		if su_anki_beyin_yikama > 75.0:
			kamera.fov = varsayilan_fov + randf_range(-2, 2)
	else:
		kamera.h_offset = 0
		kamera.v_offset = 0
		kamera.fov = lerp(kamera.fov, varsayilan_fov, 0.1)

	if Input.is_action_just_pressed("Fire") and not sarj_oluyor:
		normal_ates_et()
	if Input.is_action_just_pressed("alt_fire"):
		sarj_oluyor = true
		if sarj_sesi: sarj_sesi.play()
	if Input.is_action_pressed("alt_fire") and sarj_oluyor:
		sarj_suresi += delta
		if sarj_suresi > max_sarj_suresi: sarj_suresi = max_sarj_suresi
	if Input.is_action_just_released("alt_fire"):
		if sarj_sesi: sarj_sesi.stop()
		if sarj_suresi >= max_sarj_suresi: buyuk_lazer_at()
		sarj_oluyor = false
		sarj_suresi = 0.0

	if robot_el:
		robot_el.position.z = lerp(robot_el.position.z, -0.8, delta * 12.0)


func normal_ates_et():
	if ates_sesi:
		ates_sesi.play()


	var space_state = get_world_3d().direct_space_state
	var center = get_viewport().get_visible_rect().size / 2

	var ray_origin = kamera.project_ray_origin(center)
	var ray_dir = kamera.project_ray_normal(center)
	var ray_end = ray_origin + ray_dir * 200.0

	var query = PhysicsRayQueryParameters3D.create(ray_origin, ray_end)
	query.exclude = [self]

	var result = space_state.intersect_ray(query)

	var hedef = ray_end

	if result:
		hedef = result.position
		_vurus_efekti_olustur(result)

		if result.collider and result.collider.has_method("hasar_al"):
			result.collider.hasar_al(normal_lazer_hasari)


	if lazer_gorseli:
		lazer_gorseli.show()

		var start = mermi_cikisi.global_transform.origin
		var dir = (hedef - start).normalized()

		lazer_gorseli.global_transform.origin = start
		lazer_gorseli.look_at(start + dir, Vector3.UP)


		lazer_gorseli.rotation_degrees.x -= 90

	await get_tree().create_timer(0.05).timeout

	if lazer_gorseli:
		lazer_gorseli.hide()

func buyuk_lazer_at():
	if ates_sesi:
		ates_sesi.play()


	var space_state = get_world_3d().direct_space_state
	var center = get_viewport().get_visible_rect().size / 2

	var ray_origin = kamera.project_ray_origin(center)
	var ray_dir = kamera.project_ray_normal(center)
	var ray_end = ray_origin + ray_dir * 200.0

	var query = PhysicsRayQueryParameters3D.create(ray_origin, ray_end)
	query.exclude = [self]

	var result = space_state.intersect_ray(query)

	var hedef = ray_end

	if result:
		hedef = result.position
		_vurus_efekti_olustur(result)

		if result.collider and result.collider.has_method("hasar_al"):
			result.collider.hasar_al(buyuk_lazer_hasari)


	if lazer_gorseli:
		lazer_gorseli.show()
		lazer_gorseli.scale = Vector3(5, 1, 5)

		var start = mermi_cikisi.global_transform.origin
		var dir = (hedef - start).normalized()

		lazer_gorseli.global_transform.origin = start
		lazer_gorseli.look_at(start + dir, Vector3.UP)

		lazer_gorseli.rotation_degrees.x -= 90

	await get_tree().create_timer(0.2).timeout

	if lazer_gorseli:
		lazer_gorseli.hide()
		lazer_gorseli.scale = Vector3(1, 1, 1)

func _vurus_efekti_olustur(sonuc):
	if vurus_sahnesi:
		var efekt = vurus_sahnesi.instantiate()
		get_tree().root.add_child(efekt)
		efekt.global_position = sonuc.position
		var look_target = sonuc.position + sonuc.normal
		var up_vec = Vector3.UP
		if abs(sonuc.normal.dot(Vector3.UP)) > 0.99: up_vec = Vector3.RIGHT
		efekt.look_at(look_target, up_vec)

func hasar_al(miktar: float):
	if hile_aktif: return
	su_anki_can -= miktar
	if hasar_efekti:
		hasar_efekti.color.a = 0.3
		get_tree().create_timer(0.1).timeout.connect( func(): if is_instance_valid(hasar_efekti): hasar_efekti.color.a = 0.0)
	beyin_yikama_degistir(miktar * 0.2)
	_barlari_guncelle()
	if su_anki_can <= 0:
		oyun_bitti()

func beyin_yikama_degistir(miktar: float):
	su_anki_beyin_yikama = clamp(su_anki_beyin_yikama + miktar, 0, max_beyin_yikama)
	_barlari_guncelle()
	if su_anki_beyin_yikama >= max_beyin_yikama:
		oyun_bitti()


func oyun_bitti():
	if yenildi_mi: return
	yenildi_mi = true
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	set_process(false)
	set_physics_process(false)
	set_process_unhandled_input(false)
	set_process_input(false)
	get_tree().paused = true
	var go_ekrani = game_over_sahnesi.instantiate()
	get_tree().root.add_child(go_ekrani)

func _on_beyin_yikama_timer_timeout():
	if not oyun_durdu:
		beyin_yikama_degistir(2.0)

func _barlari_guncelle():
	if can_gostergesi: can_gostergesi.value = su_anki_can
	if beyin_yikama_gostergesi: beyin_yikama_gostergesi.value = su_anki_beyin_yikama



func _ayarlari_baslat():
	var ses_s = get_node_or_null("Menu/AyarlarMenusu/SesSlider")
	if ses_s:
		ses_s.min_value = 0
		ses_s.max_value = 100
		var master_bus = AudioServer.get_bus_index("Master")
		var gercek_ses = db_to_linear(AudioServer.get_bus_volume_db(master_bus))
		ses_s.value = int(gercek_ses * 100.0)
		if not ses_s.value_changed.is_connected(_on_ses_slider_value_changed):
			ses_s.value_changed.connect(_on_ses_slider_value_changed)

	var e_b = get_node_or_null("Menu/AyarlarMenusu/TamEkranButtonu")
	if e_b:
		e_b.text = "Tam Ekran: ACIK" if tam_ekran else "Tam Ekran: KAPALI"
		if not e_b.pressed.is_connected(_on_tam_ekran_buttonu_pressed):
			e_b.pressed.connect(_on_tam_ekran_buttonu_pressed)

	var h_s = get_node_or_null("Menu/AyarlarMenusu/HassasiyetSlider")
	if h_s:
		h_s.min_value = 1
		h_s.max_value = 100
		h_s.value = fare_hassasiyeti * 10000.0
		if not h_s.value_changed.is_connected(_on_hassasiyet_slider_value_changed):
			h_s.value_changed.connect(_on_hassasiyet_slider_value_changed)

	var fov_s = get_node_or_null("Menu/AyarlarMenusu/FovSlider")
	if fov_s:
		fov_s.min_value = 60
		fov_s.max_value = 95
		fov_s.value = clamp(varsayilan_fov, 60, 95)
		if not fov_s.value_changed.is_connected(_on_fov_slider_value_changed):
			fov_s.value_changed.connect(_on_fov_slider_value_changed)

func _on_ses_slider_value_changed(value: float):
	if ayarlar_yukleniyor: return
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index("Master"), linear_to_db(value / 100.0))
	ayarlari_kaydet()


func _on_tam_ekran_buttonu_pressed():
	tam_ekran = !tam_ekran
	await fullscreen_uygula()

	var e_b = get_node_or_null("Menu/AyarlarMenusu/TamEkranButtonu")
	if e_b:
		e_b.text = "Tam Ekran: ACIK" if tam_ekran else "Tam Ekran: KAPALI"

	ayarlari_kaydet()



func _on_hassasiyet_slider_value_changed(value: float):
	if ayarlar_yukleniyor: return
	fare_hassasiyeti = value / 10000.0
	ayarlari_kaydet()

func _on_fov_slider_value_changed(value: float):
	if ayarlar_yukleniyor: return
	varsayilan_fov = value
	kamera.fov = value
	ayarlari_kaydet()

func ayarlari_kaydet():
	if ayarlar_yukleniyor: return
	var config = ConfigFile.new()
	config.set_value("Kamera", "hassasiyet_v6", fare_hassasiyeti)
	config.set_value("Kamera", "fov", varsayilan_fov)
	config.set_value("Ekran", "tam_ekran", tam_ekran)
	var vol = db_to_linear(AudioServer.get_bus_volume_db(AudioServer.get_bus_index("Master")))
	config.set_value("Ses", "master", vol)
	config.save(AYAR_DOSYASI)

func ayarlari_yukle():
	var config = ConfigFile.new()
	if config.load(AYAR_DOSYASI) == OK:
		fare_hassasiyeti = config.get_value("Kamera", "hassasiyet_v6", 0.002)
		varsayilan_fov = config.get_value("Kamera", "fov", 75.0)
		tam_ekran = config.get_value("Ekran", "tam_ekran", true)
		kamera.fov = varsayilan_fov
		var ses_vol = config.get_value("Ses", "master", 1.0)
		AudioServer.set_bus_volume_db(AudioServer.get_bus_index("Master"), linear_to_db(ses_vol))

		await fullscreen_uygula()


func _unhandled_input(event):
	if event is InputEventKey and event.pressed and event.keycode == KEY_P:
		hile_aktif = !hile_aktif
		if hile_aktif:
			print("SİSTEM: HİLE AKTİF!")
			su_anki_can = 999999.0
			su_anki_beyin_yikama = 0.0
			normal_lazer_hasari = 500.0
			buyuk_lazer_hasari = 1000.0
			_barlari_guncelle()
		else:
			print("SİSTEM: HİLE KAPATILDI.")
			su_anki_can = 200.0
			normal_lazer_hasari = 25.0
			buyuk_lazer_hasari = 100.0
			_barlari_guncelle()
	if event.is_action_pressed("interact"):
		if nisan_ray.is_colliding():
			var nesne = nisan_ray.get_collider()


			var kontrol_edilen = nesne
			var bulundu = false

			while kontrol_edilen != null:

				if kontrol_edilen.is_in_group("YerdekiSilah"):
					print("SİLAH BULDUM: ", kontrol_edilen.name)
					get_tree().call_group("NormalSpawnGrubu", "tetikle", 4)
					print("SİSTEM: Silah spawn emri gönderildi!")
					get_tree().call_group("AnaHarita", "diyalog_goster", "Hmm, bu silah iyi görünüyor...", 3.0)

					var silah_root = kontrol_edilen
					while silah_root.get_parent() != null and not silah_root.is_in_group("YerdekiSilah"):
						silah_root = silah_root.get_parent()

					silah_root.queue_free()

					if beyaz_cubuk: beyaz_cubuk.hide()
					if gercek_silah_el: gercek_silah_el.show()

					bulundu = true
					break


				if kontrol_edilen.has_method("interact"):
					print("ETKİLEŞİM: ", kontrol_edilen.name)


					if "Keycard" in kontrol_edilen.name or kontrol_edilen.is_in_group("Kartlar"):
						if kart_logosu:
							kart_logosu.show()
							print("LOGO AKTİF")

					kontrol_edilen.interact()
					bulundu = true
					break

				kontrol_edilen = kontrol_edilen.get_parent()

			if not bulundu:
				print("Baktığın şeyde ne grup ne de interact fonksiyonu var.")
	if event.is_action_pressed("ui_cancel"): menu_ac_kapat()
	if not oyun_durdu and event is InputEventMouseMotion:
		var rel_x = event.relative.x
		var rel_y = event.relative.y
		if su_anki_beyin_yikama >= 75.0:
			rel_x = - rel_x
			rel_y = - rel_y
		rotate_y( - rel_x * fare_hassasiyeti)
		var x_d = - rel_y * fare_hassasiyeti
		if rotasyon_x + x_d > -1.5 and rotasyon_x + x_d < 1.5:
			kamera.rotate_x(x_d)
			rotasyon_x += x_d

func menu_ac_kapat():
	oyun_durdu = !oyun_durdu
	get_tree().paused = oyun_durdu
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE if oyun_durdu else Input.MOUSE_MODE_CAPTURED)
	if oyun_durdu:
		if crosshair: crosshair.hide()
		ayarlar_yukleniyor = true
		_ayarlari_baslat()
		ayarlar_yukleniyor = false
		menu.show()
	else:
		if crosshair: crosshair.show()
		menu.hide()

func _physics_process(delta):
	if oyun_durdu: return
	if not is_on_floor():
		velocity += get_gravity() * yercekimi_carpani * delta

	var aktif_hiz = SPEED
	var aktif_kosma = SPRINT_SPEED

	if hile_aktif:
		aktif_hiz = 20
		aktif_kosma = 40

	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = JUMP_VELOCITY
	var cur_speed = aktif_kosma if Input.is_key_pressed(KEY_SHIFT) else aktif_hiz
	var input_dir = Input.get_vector("move_left", "move_right", "move_forward", "move_backward")
	if su_anki_beyin_yikama >= 50.0:
		input_dir = - input_dir
	var dir = (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	if dir:
		velocity.x = dir.x * cur_speed
		velocity.z = dir.z * cur_speed
	else:
		velocity.x = move_toward(velocity.x, 0, cur_speed)
		velocity.z = move_toward(velocity.z, 0, cur_speed)
	move_and_slide()


func _on_devam_buttonu_pressed(): menu_ac_kapat()
func _on_ayarlar_buttonu_pressed():
	ana_menu_paneli.hide()
	ayarlar_menusu.show()
func _on_cikis_buttonu_pressed(): get_tree().quit()
func _on_geri_buttonu_pressed():
	ayarlari_kaydet()
	ayarlar_menusu.hide()
	ana_menu_paneli.show()
func _on_ana_menuye_don_button_pressed():
	get_tree().paused = false
	get_tree().change_scene_to_file("res://ana_menu.tscn")

func _yazilari_beyazlat():
	var dugumler = ["GeriButtonu", "Label", "FovLabel", "TamEkranButtonu"]
	for isim in dugumler:
		var n = get_node_or_null("Menu/AyarlarMenusu/" + isim)
		if n: n.add_theme_color_override("font_color", Color.WHITE)
