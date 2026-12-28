extends Control

@export var kayma_hizi: float = 60.0
@onready var kredi_konteyner = $KrediKonteyner
var gecis_izni: bool = false

func _ready():

	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)


	kredi_konteyner.position.y = get_viewport_rect().size.y


	var ses_player = get_node_or_null("AudioStreamPlayer")
	if ses_player and ses_player.stream:
		ses_player.play()
	else:
		print("UYARI: AudioStreamPlayer bulunamadı veya müzik dosyası yok!")


	await get_tree().create_timer(5.0).timeout
	gecis_izni = true

func _process(delta):

	kredi_konteyner.position.y -= kayma_hizi * delta

	if kredi_konteyner.position.y < - kredi_konteyner.get_minimum_size().y - 100:
		ana_menuye_don()

func _input(event):
	if gecis_izni:
		if (event is InputEventKey or event is InputEventMouseButton) and event.pressed:
			ana_menuye_don()

func ana_menuye_don():
	get_tree().change_scene_to_file("res://ana_menu.tscn")
