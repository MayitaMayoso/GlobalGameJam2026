extends Node

@onready var camera_2d: Camera2D = $"../Camera2D"
const CHARACTER = preload("uid://cj2gbn7thyfc6")

func _ready() -> void:
	var screen_size = get_viewport().get_visible_rect().size / camera_2d.zoom
	var cam_pos = camera_2d.global_position
	
	var limit_left = cam_pos.x - (screen_size.x / 2)
	var limit_right = cam_pos.x + (screen_size.x / 2)
	var limit_top = cam_pos.y - (screen_size.y / 2)
	var limit_bottom = cam_pos.y + (screen_size.y / 2)

	for i in range(20):
		var instance = CHARACTER.instantiate()
		
		instance.position.x = randf_range(limit_left, limit_right)
		instance.position.y = randf_range(limit_top, limit_bottom)
		
		get_parent().add_child.call_deferred(instance)
		
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("game_restart"):
		get_tree().reload_current_scene()
