@tool
@icon("res://addons/phantom_camera/icons/phantom_camera_camera_3d_resource.svg")
class_name Camera3DResource
extends Resource






enum KeepAspect{
	KEEP_WIDTH = 0, 
	KEEP_HEIGHT = 1, 
}

enum ProjectionType{
	PERSPECTIVE = 0, 
	ORTHOGONAL = 1, 
	FRUSTUM = 2, 
}


@export var keep_aspect: KeepAspect = KeepAspect.KEEP_HEIGHT:
	set(value):
		keep_aspect = value
		emit_changed()
	get:
		return keep_aspect


@export_flags_3d_render var cull_mask: int = 1048575:
	set(value):
		cull_mask = value
		emit_changed()
	get:
		return cull_mask


@export_range(0.0, 1.0, 0.001, "or_greater", "or_less", "hide_slider", "suffix:m") var h_offset: float = 0.0:
	set(value):
		h_offset = value
		emit_changed()
	get:
		return h_offset


@export_range(0.0, 1.0, 0.001, "or_greater", "or_less", "hide_slider", "suffix:m") var v_offset: float = 0.0:
	set(value):
		v_offset = value
		emit_changed()


@export var projection: ProjectionType = ProjectionType.PERSPECTIVE:
	set(value):
		projection = value
		notify_property_list_changed()
		emit_changed()
	get:
		return projection


@export_range(1.0, 179.0, 0.1, "degrees") var fov: float = 75.0:
	set(value):
		fov = value
		emit_changed()
	get:
		return fov


@export_range(0.001, 100.0, 0.001, "suffix:m", "or_greater") var size: float = 1.0:
	set(value):
		size = value
		emit_changed()
	get:
		return size


@export var frustum_offset: Vector2 = Vector2.ZERO:
	set(value):
		frustum_offset = value
		emit_changed()
	get:
		return frustum_offset


@export_range(0.001, 10.0, 0.001, "suffix:m", "or_greater") var near: float = 0.05:
	set(value):
		near = value
		emit_changed()
	get:
		return near


@export_range(0.01, 4000.0, 0.001, "suffix:m", "or_greater") var far: float = 4000.0:
	set(value):
		far = value
		emit_changed()
	get:
		return far


func _validate_property(property: Dictionary) -> void :
	if property.name == "fov" and not projection == ProjectionType.PERSPECTIVE:
		property.usage = PROPERTY_USAGE_NO_EDITOR

	if property.name == "size" and projection == ProjectionType.PERSPECTIVE:
		property.usage = PROPERTY_USAGE_NO_EDITOR

	if property.name == "frustum_offset" and not projection == ProjectionType.FRUSTUM:
		property.usage = PROPERTY_USAGE_NO_EDITOR
