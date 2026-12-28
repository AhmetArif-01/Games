@tool
extends VBoxContainer



@onready var updater: Control = %UpdateButton
@onready var viewfinder: Control = %ViewfinderPanel





var editor_plugin: EditorPlugin






func _ready():
	updater.editor_plugin = editor_plugin
