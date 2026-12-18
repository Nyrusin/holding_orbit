extends Camera3D
class_name GameCamera

@export var _panning_weight: float = 0.25
@export var player_focus_bias: float = 0.5

var focused_object: OrbitObject
var player_ref: Player


func _ready() -> void:
	Signals.player_orbit_changed.connect(_on_orbit_change)


func _physics_process(_delta: float) -> void:
	if focused_object == null: return
	
	var interp_x: float = 0.0
	var interp_z: float = 0.0
	
	if player_ref:
		interp_x = lerp(focused_object.global_position.x, player_ref.global_position.x, player_focus_bias)
		interp_z = lerp(focused_object.global_position.z, player_ref.global_position.z, player_focus_bias)
	else:
		interp_x = focused_object.global_position.x
		interp_z = focused_object.global_position.z
	
	global_position.x = lerp(global_position.x, interp_x, _panning_weight)
	global_position.z = lerp(global_position.z, interp_z, _panning_weight)


func _on_orbit_change(new_orbit: OrbitObject) -> void:
	focused_object = new_orbit
	
	if player_ref == null:
		player_ref = get_tree().get_first_node_in_group("player")
