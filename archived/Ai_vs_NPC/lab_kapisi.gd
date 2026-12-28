extends StaticBody3D


@onready var anim_player = $AnimationPlayer


var kapi_acik: bool = false
var anahtar_kart_bende: bool = false

func _ready():
	add_to_group("LabKapisi")


func scanner_etkilesimi():
	print("--- TARAYICI SİNYALİ ALINDI ---")

	if anahtar_kart_bende:
		if not kapi_acik:
			print("Erişim onaylandı, kapı açılıyor...")
			kapi_calistir()
		else:
			print("Kapı zaten açık, işlem iptal.")
	else:

		get_tree().call_group("AnaHarita", "diyalog_goster", "Bir yerden keycard bulmam lazım...", 3.0)
		print("ERİŞİM ENGELLENDİ: Geçerli bir Keycard bulunamadı!")


func kapi_calistir():
	kapi_acik = true

	if anim_player.has_animation("kapi.ac"):
		anim_player.play("kapi.ac")


		get_tree().call_group("AnaHarita", "diyalog_goster", "Bu ses de ne böyle? Kontrol etmem gerek...", 4.0)

		print("Animasyon: kapi.ac oynatılıyor.")
	else:
		print("HATA: AnimationPlayer içinde 'kapi.ac' bulunamadı!")

	await get_tree().create_timer(3.0).timeout

	if anim_player.has_animation("kapi.ac"):
		anim_player.play_backwards("kapi.ac")
		print("Kapı otomatik kapanıyor.")

	kapi_acik = false

func kart_alindi():
	anahtar_kart_bende = true
	print("SİSTEM: Kart yetkisi bu kapı için aktif edildi.")
