extends Area3D

@export var temizleme_hizi: float = 15.0
@export var sifa_hizi: float = 10.0
var oyuncu_bar_icinde: bool = false
var hedef_oyuncu = null

func _ready():
	if not body_entered.is_connected(_on_bar_entered):
		body_entered.connect(_on_bar_entered)
	if not body_exited.is_connected(_on_bar_exited):
		body_exited.connect(_on_bar_exited)

func _on_bar_entered(body):
	if body.is_in_group("Oyuncu"):
		oyuncu_bar_icinde = true
		hedef_oyuncu = body

func _on_bar_exited(body):
	if body == hedef_oyuncu:
		oyuncu_bar_icinde = false
		hedef_oyuncu = null

func _process(delta):
	if oyuncu_bar_icinde and hedef_oyuncu:

		if hedef_oyuncu.has_method("beyin_yikama_degistir"):
			hedef_oyuncu.beyin_yikama_degistir( - temizleme_hizi * delta)


		if "su_anki_can" in hedef_oyuncu and "max_can" in hedef_oyuncu:
			if hedef_oyuncu.su_anki_can < hedef_oyuncu.max_can:
				hedef_oyuncu.su_anki_can += sifa_hizi * delta

				hedef_oyuncu.su_anki_can = min(hedef_oyuncu.su_anki_can, hedef_oyuncu.max_can)


				if hedef_oyuncu.has_method("_barlari_guncelle"):
					hedef_oyuncu._barlari_guncelle()


func _on_kapi_acma_alani_body_entered(_body):
	var anim = find_child("AnimationPlayer", true, false)
	if anim: anim.play("Open_Capsule")

func _on_kapi_acma_alani_body_exited(_body):
	var anim = find_child("AnimationPlayer", true, false)
	if anim: anim.play_backwards("Open_Capsule")
