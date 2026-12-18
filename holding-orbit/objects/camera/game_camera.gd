extends Camera3D
class_name GameCamera

@export var _panning_weight: float = 0.25

var focused_object: OrbitObject

func _ready() -> void:
	Signals.player_orbit_changed.connect(_on_orbit_change)


func _physics_process(_delta: float) -> void:
	if focused_object == null: return
	global_position.x = lerp(global_position.x, focused_object.global_position.x, _panning_weight)
	global_position.z = lerp(global_position.z, focused_object.global_position.z, _panning_weight)


func _on_orbit_change(new_orbit: OrbitObject) -> void:
	focused_object = new_orbit
