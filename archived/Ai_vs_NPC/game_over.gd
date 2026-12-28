extends CanvasLayer

func _ready():
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)

func _on_tekrar_dene_button_pressed():
	get_tree().paused = false

	get_tree().reload_current_scene()


	queue_free()

func _on_ana_menu_button_pressed():

	get_tree().paused = false


	get_tree().change_scene_to_file("res://ana_menu.tscn")

	queue_free()
