extends Control


@export var oyun_sahnesi_yolu: String = "res://harita.tscn"
const AYAR_DOSYASI = "user://game_settings_v6.cfg"


@onready var ana_menu_vbox = $VBoxContainer
@onready var ayarlar_paneli = $AyarlarMenusu
@onready var menu_muzigi = $MenuMuzigi


@onready var sens_slider = $AyarlarMenusu / HassasiyetSlider
@onready var fov_slider = $AyarlarMenusu / FovSlider
@onready var ses_slider = $AyarlarMenusu / SesSlider
@onready var tam_ekran_butonu = $AyarlarMenusu / TamEkranButtonu

var tam_ekran: bool = true


func fullscreen_uygula():
	if tam_ekran:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	else:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
		await get_tree().create_timer(0.05).timeout
		DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_BORDERLESS, false)

		DisplayServer.window_set_size(Vector2i(1152, 648))

func _ready():
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	if ayarlar_paneli: ayarlar_paneli.hide()
	if ana_menu_vbox: ana_menu_vbox.show()

	if menu_muzigi:
		menu_muzigi.play()

	_slider_ayarlarini_yap()
	ayarlari_yukle()

func _slider_ayarlarini_yap():
	if sens_slider:
		sens_slider.min_value = 1
		sens_slider.max_value = 100

	if fov_slider:
		fov_slider.min_value = 60
		fov_slider.max_value = 100

	if ses_slider:
		ses_slider.min_value = 0
		ses_slider.max_value = 100
		if not ses_slider.value_changed.is_connected(_on_ses_slider_value_changed):
			ses_slider.value_changed.connect(_on_ses_slider_value_changed)



func _on_baslat_buttonu_pressed():
	if menu_muzigi:
		menu_muzigi.stop()
	get_tree().change_scene_to_file(oyun_sahnesi_yolu)

func _on_ayarlar_buttonu_pressed():
	if ana_menu_vbox: ana_menu_vbox.hide()
	if ayarlar_paneli: ayarlar_paneli.show()
	_yazi_guncelle()

func _on_cikis_buttonu_pressed():
	get_tree().quit()



func _on_geri_buttonu_pressed():
	ayarlari_kaydet()
	if ayarlar_paneli: ayarlar_paneli.hide()
	if ana_menu_vbox: ana_menu_vbox.show()

func _on_tam_ekran_buttonu_pressed():
	if tam_ekran_butonu: tam_ekran_butonu.disabled = true

	tam_ekran = !tam_ekran
	await fullscreen_uygula()
	_yazi_guncelle()
	ayarlari_kaydet()

	if tam_ekran_butonu: tam_ekran_butonu.disabled = false

func _yazi_guncelle():
	if tam_ekran_butonu:
		tam_ekran_butonu.text = "Tam Ekran: ACIK" if tam_ekran else "Tam Ekran: KAPALI"

func _on_ses_slider_value_changed(value: float):
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index("Master"), linear_to_db(value / 100.0))



func ayarlari_kaydet():
	var config = ConfigFile.new()
	if fov_slider: config.set_value("Kamera", "fov", fov_slider.value)
	if sens_slider: config.set_value("Kamera", "hassasiyet_v6", sens_slider.value / 10000.0)
	config.set_value("Ekran", "tam_ekran", tam_ekran)
	config.set_value("Ses", "master", ses_slider.value / 100.0)
	config.save(AYAR_DOSYASI)

func ayarlari_yukle():
	var config = ConfigFile.new()
	var err = config.load(AYAR_DOSYASI)

	if err == OK:
		if fov_slider: fov_slider.value = config.get_value("Kamera", "fov", 75.0)

		var s_val_sens = config.get_value("Kamera", "hassasiyet_v6", 0.002)
		if sens_slider: sens_slider.value = s_val_sens * 10000.0

		var s_val = config.get_value("Ses", "master", 1.0)
		if ses_slider: ses_slider.value = s_val * 100.0
		AudioServer.set_bus_volume_db(AudioServer.get_bus_index("Master"), linear_to_db(s_val))

		tam_ekran = config.get_value("Ekran", "tam_ekran", true)
		fullscreen_uygula()
		_yazi_guncelle()
