@tool
@icon("res://addons/phantom_camera/icons/phantom_camera_tween_director_resource.svg")
class_name TweenDirectorResource
extends Resource










enum Type{
	PHANTOM_CAMERA = 0, 
	TWEEN_RESOURCE = 1, 
	ANY = 2, 
}







@export var tween_resource: PhantomCameraTween = null:
	set = set_tween_resource, 
	get = get_tween_resource


@export_group("From")


@export var from_type: Type = Type.PHANTOM_CAMERA:
	set = set_from_type, 
	get = get_from_type


@export_node_path("PhantomCamera2D", "PhantomCamera3D") var from_phantom_cameras: Array[NodePath] = []:
	set = set_from_phantom_cameras, 
	get = get_from_phantom_cameras




@export var from_tween_resources: Array[PhantomCameraTween] = []:
	set = set_from_tween_resources, 
	get = get_from_tween_resources

@export_group("To")


@export var to_type: Type = Type.PHANTOM_CAMERA:
	set = set_to_type, 
	get = get_to_type


@export_node_path("PhantomCamera2D", "PhantomCamera3D") var to_phantom_cameras: Array[NodePath] = []:
	set = set_to_phantom_cameras, 
	get = get_to_phantom_cameras




@export var to_tween_resources: Array[PhantomCameraTween] = []:
	set = set_to_tween_resources, 
	get = get_to_tween_resources






func _validate_property(property: Dictionary) -> void :
	if property.name == "from_phantom_cameras" and from_type != Type.PHANTOM_CAMERA:
		property.usage = PROPERTY_USAGE_NO_EDITOR
	if property.name == "from_tween_resources" and from_type != Type.TWEEN_RESOURCE:
		property.usage = PROPERTY_USAGE_NO_EDITOR

	if property.name == "to_phantom_cameras" and to_type != Type.PHANTOM_CAMERA:
		property.usage = PROPERTY_USAGE_NO_EDITOR
	if property.name == "to_tween_resources" and to_type != Type.TWEEN_RESOURCE:
		property.usage = PROPERTY_USAGE_NO_EDITOR







func set_tween_resource(value: PhantomCameraTween) -> void :
	tween_resource = value


func get_tween_resource() -> PhantomCameraTween:
	return tween_resource



func set_from_type(value: Type) -> void :
	from_type = value
	notify_property_list_changed()


func get_from_type() -> Type:
	return from_type



func set_from_phantom_cameras(value: Array[NodePath]) -> void :
	from_phantom_cameras = value


func get_from_phantom_cameras() -> Array[NodePath]:
	return from_phantom_cameras



func set_from_tween_resources(value: Array[PhantomCameraTween]) -> void :
	from_tween_resources = value


func get_from_tween_resources() -> Array[PhantomCameraTween]:
	return from_tween_resources



func set_to_type(value: Type) -> void :
	to_type = value
	notify_property_list_changed()


func get_to_type() -> Type:
	return to_type



func set_to_phantom_cameras(value: Array[NodePath]) -> void :
	to_phantom_cameras = value


func get_to_phantom_cameras() -> Array[NodePath]:
	return to_phantom_cameras



func set_to_tween_resources(value: Array[PhantomCameraTween]) -> void :
	to_tween_resources = value


func get_to_tween_resources() -> Array[PhantomCameraTween]:
	return to_tween_resources
