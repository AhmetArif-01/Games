@tool
@icon("res://addons/phantom_camera/icons/phantom_camera_tween_director.svg")
class_name PhantomCameraTweenDirector
extends Node









const _constants = preload("res://addons/phantom_camera/scripts/phantom_camera/phantom_camera_constants.gd")







@export var tween_director: Array[TweenDirectorResource] = []:
	set = set_tween_director, 
	get = get_tween_director






var _pcam_manager: Node = null






func _enter_tree() -> void :
	_pcam_manager = Engine.get_singleton(_constants.PCAM_MANAGER_NODE_NAME)
	if is_instance_valid(_pcam_manager):
		_pcam_manager.pcam_tween_director_added(self)


func _exit_tree() -> void :
	_pcam_manager.pcam_tween_director_removed(self)







func set_tween_director(value: Array[TweenDirectorResource]) -> void :
	tween_director = value


func get_tween_director() -> Array[TweenDirectorResource]:
	return tween_director
