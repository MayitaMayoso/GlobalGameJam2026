extends CharacterBody2D


@export var SPEED : float = 300.0
@export var ACCELERATION : float = 10.0


func _physics_process(delta: float) -> void:
	var direction := Vector2(Input.get_axis("ui_left", "ui_right"), Input.get_axis("ui_up", "ui_down"))
	direction = direction.normalized()
	
	if direction:
		velocity.x = move_toward(velocity.x, (direction * SPEED).x, ACCELERATION)
		velocity.y = move_toward(velocity.y, (direction * SPEED).y, ACCELERATION)
	else:
		velocity.x = move_toward(velocity.x, 0., ACCELERATION * .8)
		velocity.y = move_toward(velocity.y, 0., ACCELERATION * .8)

	move_and_slide()
