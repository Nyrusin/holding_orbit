extends Area3D
class_name OrbitObject


@export var orbit_paths: Array[Path3D] ## First path assumed as primary orbit
@export var gravity_factor: float = 0.25


signal orbit_entered(body: OrbitControlComponent, orbit_id: int)

const PrimaryOrbit: int = 0

func _ready() -> void:
	orbit_entered.connect(_on_orbit_enter)

func add_path_follower(body: OrbitControlComponent, orbit_id: int = PrimaryOrbit) -> PathFollow3D:
	if orbit_paths[orbit_id] == null: return
	
	if body.orbit_path_follower:
		if body.orbit_path_follower.get_parent() == orbit_paths[orbit_id]: return
	
	var new_path_follow := PathFollow3D.new()
	orbit_paths[orbit_id].add_child(new_path_follow)
	## test 
	new_path_follow.progress = orbit_paths[orbit_id].curve.get_closest_offset(body.parent.global_position)
	return new_path_follow


func _on_orbit_enter(body: OrbitControlComponent, orbit_id = PrimaryOrbit) -> void:
	if body.orbiting_path == orbit_paths[orbit_id]: return
	
	
	add_path_follower(body, orbit_id)
