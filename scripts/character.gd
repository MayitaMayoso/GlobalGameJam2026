extends Node2D

# Movement
@export var SPEED : float = 70.0
@export var ACCELERATION : float = 7.0
@export var MIN_SCALE : float = 0.65
@export var MAX_SCALE : float = 1.5

# Sprites
@onready var body: AnimatedSprite2D = $Jump/Body
@onready var face: AnimatedSprite2D = $Jump/Mask/Face
@onready var eyes: AnimatedSprite2D = $Jump/Mask/Eyes
@onready var nose: AnimatedSprite2D = $Jump/Mask/Nose
@onready var mouth: AnimatedSprite2D = $Jump/Mask/Mouth

@onready var jump: Node2D = $Jump
@onready var mask: Node2D = $Jump/Mask
@onready var mask_pos_1: Node2D = $Jump/MaskPos1
@onready var mask_pos_2: Node2D = $Jump/MaskPos2
@onready var mask_pos_3: Node2D = $Jump/MaskPos3
@onready var mask_pos_4: Node2D = $Jump/MaskPos4

@onready var timer: Timer = $Timer

var angle : float
var direction : Vector2
var initial_scale : Vector2

var dancer_rotation : float = 1.0
var dancer_rotation_target : float = 1.0
var squish_squash : Vector2 = Vector2(1., 1.)
var time : float

func _ready() -> void:
	time += randf() * .1 + randi() * 10.
	angle = randf() * 2.0 * PI
	initial_scale = scale
	dancer_rotation_target = (randi() % 2) * 2 - 1
	dancer_rotation = dancer_rotation_target
	
	#timer.start(1.)
	
	randomize_dancer()
	
func randomize_dancer() -> void:
	body.frame = randi() % body.sprite_frames.get_frame_count("default")
	face.frame = randi() % face.sprite_frames.get_frame_count("default")
	eyes.frame = randi() % eyes.sprite_frames.get_frame_count("default")
	nose.frame = randi() % nose.sprite_frames.get_frame_count("default")
	mouth.frame = randi() % mouth.sprite_frames.get_frame_count("default")
	
	mask.position = [mask_pos_1.position, mask_pos_2.position, mask_pos_3.position, mask_pos_4.position][body.frame]
	var hue = randf()
	body.modulate = Color.from_hsv(hue, .1, 1.)
	face.modulate = Color.from_hsv(hue, .4, .8)
	
	
func _physics_process(delta: float) -> void:
	time += delta
	
	move(delta)
	
	apply_perspective()
	
	if (randf() < 1./100. and abs(dancer_rotation) > .95 and false):
		dancer_rotation_target *= -1
	
func move(delta: float):
	var cam = get_parent().get_node("Camera2D")
	if not cam: return

	var screen_size = Vector2(.9, .7) * get_viewport().get_visible_rect().size / cam.zoom
	var cam_pos = cam.global_position

	var limit_left = cam_pos.x - (screen_size.x / 2)
	var limit_right = cam_pos.x + (screen_size.x / 2)
	var limit_top = cam_pos.y - (screen_size.y / 2)
	var limit_bottom = cam_pos.y + (screen_size.y / 2)

	# 1. Calculamos la dirección actual basada en el ángulo
	direction = Vector2.from_angle(angle) # Forma más corta de hacer Vector2(cos, sin)

	# 2. Predecimos la siguiente posición
	var next_pos = position + (direction * delta)

	# 3. Rebote real: Modificamos el ÁNGULO para que la dirección cambie
	if next_pos.x < limit_left or next_pos.x > limit_right:
		angle = PI - angle # Rebote horizontal

	if next_pos.y < limit_top or next_pos.y > limit_bottom:
		angle = -angle # Rebote vertical

	# 4. Actualizamos la velocidad con el nuevo ángulo (si rebotó) o el actual
	direction = Vector2.from_angle(angle)
	position += direction * delta * SPEED
	
	position.x = clamp(position.x, limit_left, limit_right)
	position.y = clamp(position.y, limit_top, limit_bottom)
	var x = time
	var a = 0.2
	jump.position.y = -30 * pow((cos((x-.025) * 8.) + 1.)/2., 5.)
	dancer_rotation = sin(x) / sqrt(a*a+sin(x)*sin(x))
	rotation = sin(x * 4.) * .1
	
func apply_perspective() -> void:
	var cam = get_parent().get_node("Camera2D")
	
	var screen_size = get_viewport().get_visible_rect().size / cam.zoom
	var cam_pos = cam.global_position
	
	var limit_top = cam_pos.y - (screen_size.y / 2)
	var limit_bottom = cam_pos.y + (screen_size.y / 2)
	
	#dancer_rotation = lerp(dancer_rotation, dancer_rotation_target, .075)
	squish_squash = lerp(squish_squash, Vector2.ONE, 0.05)
	scale = initial_scale * remap(global_position.y, limit_top, limit_bottom, MIN_SCALE, MAX_SCALE) * Vector2(sign(dancer_rotation) * max(abs(dancer_rotation), 0.1), 1.) * squish_squash
	body.modulate = Color.from_hsv(body.modulate.h, .1, remap(global_position.y, limit_top, limit_bottom, .5, 1.))
	

func _on_timer_timeout() -> void:
	var intensity = 0.2
	squish_squash = Vector2(1.-intensity, 1. + intensity)
	jump.position.y = -40.
	#timer.start(1.)
	


func _on_area_2d_area_entered(area: Area2D) -> void:
	var bounce_direction = global_position - area.global_position
	direction = lerp(direction, bounce_direction, .1)
	angle =  direction.angle()
	position += bounce_direction.normalized()
