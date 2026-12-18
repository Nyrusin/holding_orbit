extends Node
class_name HealthComponent

@export var max_health: int = 3
@export var starting_health: int = 3
@export var queue_free_on_death: bool = true

var health: int = 0

signal damage_taken
signal health_depleted

func _ready() -> void:
	health_depleted.connect(_on_health_depletion)
	health = starting_health


func take_damage(damage: int) -> void:
	health = clampi(health - damage, 0, max_health)
	damage_taken.emit()
	
	if health <= 0:
		health_depleted.emit()

func _on_health_depletion() -> void:
	if queue_free_on_death:
		get_parent().queue_free()
