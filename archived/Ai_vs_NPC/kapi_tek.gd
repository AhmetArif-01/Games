extends Node3D

@onready var anim = $Hareketli_Parca / AnimationPlayer
var is_moving = false

func interact():
	if is_moving: return

	is_moving = true
	anim.play("Acilma")
	print("Kapı açılıyor.")

	await get_tree().create_timer(3.0).timeout

	anim.play_backwards("Acilma")
	print("Kapı kapanıyor.")

	await anim.animation_finished
	is_moving = false
