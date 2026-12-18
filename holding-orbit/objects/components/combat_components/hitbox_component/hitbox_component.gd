extends Area3D
class_name HitboxComponent

@export var health_component: HealthComponent

func _ready() -> void:
	pass

func take_damage(damage: int) -> void:
	health_component.take_damage(damage)
