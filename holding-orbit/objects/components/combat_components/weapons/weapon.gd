extends Node3D
class_name Weapon

@onready var cooldown_timer: Timer = $CooldownTimer

@export var bullet_spawner: Marker3D
@export var bullet_scene: PackedScene

@export var weapon_damage: int = 1
@export var attack_cooldown: float = 0.25
@export var bullet_speed: float = 5.0
@export var bullet_travel_time: float = 1.5
@export var piercing: bool = false

func _physics_process(_delta: float) -> void:
	if get_parent() is Player:
		if Input.is_action_pressed("attack"):
			fire_weapon()

func _instantiate_bullet() -> Bullet:
	var new_bullet: Bullet = bullet_scene.instantiate()

	new_bullet.damage = weapon_damage
	new_bullet.projectile_speed = bullet_speed
	new_bullet.travel_time = bullet_travel_time
	new_bullet.piercing = piercing
	
	
	if get_parent() is Player: # ignore player, only seek enemies
		new_bullet.set_collision_mask_value(4, false)
		new_bullet.set_collision_mask_value(5, true) 
	
	Global.main_node.current_3d_scene.add_child(new_bullet,false)
	new_bullet.global_transform = bullet_spawner.global_transform
	return new_bullet

func fire_weapon() -> void:
	if cooldown_timer.is_stopped():
		_instantiate_bullet()
		cooldown_timer.start(attack_cooldown)
