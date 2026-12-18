extends Area3D
class_name Bullet

@onready var life_timer: Timer = $LifeTimer

@export var damage: int = 1
@export var projectile_speed: float = 1.0
@export var travel_time: float = 3.0
@export var piercing: bool = false


func _ready() -> void:
	life_timer.start(travel_time)

func _physics_process(_delta: float) -> void:
	global_position += projectile_speed * _delta * global_basis.z


func _on_area_entered(area: Area3D) -> void:
	if area is HitboxComponent:
		area.take_damage(damage)
	
	if not piercing: 
		queue_free()

func _on_life_timer_timeout() -> void:
	queue_free()
