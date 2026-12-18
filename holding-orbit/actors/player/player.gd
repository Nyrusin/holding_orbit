extends Actor
class_name Player


func _physics_process(_delta: float) -> void:
	direction = Input.get_axis("move_left", "move_right")
	
	if direction:
		speed = clampf(speed + ACCELERATION * _delta, 0.0, MAX_SPEED)
	else:
		speed = lerp(speed, 0.0, 0.05)
	
	move_and_slide()
