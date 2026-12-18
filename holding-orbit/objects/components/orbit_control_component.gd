extends Area3D
class_name OrbitControlComponent


@export var orbiting_object: OrbitObject
@export var orbit_path_follower: PathFollow3D

@export_category("Orbit Controls")
@export var auto_orbit: bool = false
@export var preferred_orbit: PreferredOrbit
@export var auto_orbit_speed: float = 0.05
@export var max_orbit_speed: float = 0.20
@export var auto_orbit_direction: OrbitDirection

enum OrbitDirection{
	Stationary,Left,Right
}
enum PreferredOrbit{
	PrimaryOrbit = 0,
	MoonOrbit = 1,
	EnemyOrbit = 2
}

const DefaultGravityFactor: float = 0.25

var orbits_in_range: Array[OrbitObject] = []
var current_orbit: OrbitObject
var parent: Node3D

var orbit_speed: float = 0.0
var orbit_direction: float = 0.0
var orbit_velocity: float = 0.0

signal orbit_swapped

func _ready() -> void:
	orbit_swapped.connect(_on_orbit_swap)
	parent = get_parent()
	
	if auto_orbit:
		orbit_direction = get_auto_orbit_direction()

func _input(_event: InputEvent) -> void:
	if not parent is Player: return
	
	if Input.is_action_just_pressed("change_orbit"):
		orbit_swapped.emit()

func _physics_process(_delta: float) -> void:
	if auto_orbit:
		orbit_speed = clampf(auto_orbit_speed, 0.0, max_orbit_speed)
	elif parent is Actor:
		orbit_speed = parent.speed
		orbit_direction = parent.direction
		max_orbit_speed = parent.MAX_SPEED
	

	orbit_velocity = move_toward(orbit_velocity, orbit_speed * orbit_direction, get_gravity_factor() * _delta)
	
	if orbit_path_follower:
		orbit_path_follower.progress += orbit_velocity
		parent.global_position.x = lerp(parent.global_position.x, orbit_path_follower.global_position.x, 0.25)
		parent.global_position.z = lerp(parent.global_position.z, orbit_path_follower.global_position.z, 0.25)
	
	if orbiting_object:
		var outward_vector: Vector3 = orbiting_object.global_position.direction_to(parent.global_position)
		parent.look_at(parent.global_position + outward_vector)

func get_gravity_factor() -> float:
	if orbiting_object:
		return orbiting_object.gravity_factor
	else:
		return DefaultGravityFactor

func get_closest_orbit():
	if orbits_in_range.is_empty(): return
	
	var closest_object: OrbitObject = orbits_in_range[0]
	if orbits_in_range.size() == 1: 
		return closest_object
	
	var closest_distance: float = global_position.distance_to(closest_object.global_position)
	
	for object in orbits_in_range:
		var distance: float = (global_position).distance_to(object.global_position)
		if distance < closest_distance:
			closest_object = object
			closest_distance = distance
	
	return closest_object

func get_auto_orbit_direction() -> float:
	var output_dir: float = 0.0
	match auto_orbit_direction:
		OrbitDirection.Stationary:
			output_dir = 0.0
		OrbitDirection.Left:
			output_dir = -1.0
		OrbitDirection.Right:
			output_dir = 1.0
	
	return output_dir

func set_new_orbit(object: OrbitObject) -> void:
	if orbit_path_follower:
		if orbit_path_follower.get_parent() == object.orbit_paths[preferred_orbit]: return
		else:
			orbit_path_follower.queue_free()
	
	orbiting_object = object
	orbit_path_follower = object.add_path_follower(self, preferred_orbit)
	parent.reparent(orbit_path_follower)
	if parent is Player:
		Signals.player_orbit_changed.emit(orbiting_object)


# Signals
func _on_area_entered(area: Area3D) -> void:
	if area is OrbitObject:
		if area == orbiting_object: return
		orbits_in_range.append(area)

func _on_area_exited(area: Area3D) -> void:
	if area is OrbitObject and orbits_in_range.has(area):
		orbits_in_range.erase(area)

func _on_orbit_swap() -> void:
	if orbits_in_range.is_empty(): return
	
	var closest_orbit: OrbitObject = get_closest_orbit()
	set_new_orbit(closest_orbit)
