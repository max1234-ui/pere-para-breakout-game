extends CharacterBody2D

@export var movementSpeed = 800

func _physics_process(delta):
	var direction = Input.get_axis("ui_left", "ui_right")
	velocity.x = direction * movementSpeed
	velocity.y = 0
	move_and_slide()
	position.x = clamp(position.x, 0, 900)
