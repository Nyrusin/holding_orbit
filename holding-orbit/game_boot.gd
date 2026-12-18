extends Node
class_name Main

@onready var game: Node3D = $Game
@export var world_3d : Node3D
@export var world_2d : Node2D
@export var gui : Control

const EARTH_LEVEL_PATH: String = "res://levels/lv_earth/level_earth.tscn"

# Variables
var current_3d_scene
var current_2d_scene
var current_gui_scene

# Signals
func _ready() -> void:
	Global.main_node = self
	change_3d_scene(EARTH_LEVEL_PATH)
	#change_gui_scene(UI_SCENE)
	#DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)


func change_3d_scene(new_scene: String, delete: bool = true, keep_running: bool = false) -> void:
	if current_3d_scene != null:
		if delete:
			current_3d_scene.queue_free()
		elif keep_running:
			current_3d_scene.visible = false
		else:
			gui.remove_child(current_3d_scene)
	
	var new = load(new_scene).instantiate()
	
	world_3d.add_child(new)
	current_3d_scene = new
	Global.level_loaded.emit()


func change_gui_scene(new_scene : String, delete : bool = true, keep_running: bool = false) -> void:
	if current_gui_scene != null:
		if delete:
			current_gui_scene.queue_free()
		elif keep_running:
			current_gui_scene.visible = false
		else:
			gui.remove_child(current_gui_scene)
	var new = load(new_scene).instantiate()
	gui.add_child(new)
	current_gui_scene = new
