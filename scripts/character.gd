extends CharacterBody2D

@export var SPEED : float = 70.0
@export var ACCELERATION : float = 7.0

var angle : int
var direction : Vector2

func _ready() -> void:
	$ColorRect.color = Color.from_hsv(randf(), .2, .8)
	angle = randf() * 2.0 * PI
	
func _physics_process(delta: float) -> void:
	var 	direction = Vector2(cos(angle), sin(angle))
	
	if direction:
		velocity.x = move_toward(velocity.x, (direction * SPEED).x, ACCELERATION)
		velocity.y = move_toward(velocity.y, (direction * SPEED).y, ACCELERATION)
	else:
		velocity.x = move_toward(velocity.x, 0, ACCELERATION * .8)
		velocity.y = move_toward(velocity.y, 0, ACCELERATION * .8)

	move_and_slide()
