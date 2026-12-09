extends Node2D

@onready var farm_scene = "res://Scenes/Levels/Farm.tscn" 

func _on_play_button_pressed() -> void:
	get_tree().change_scene_to_file(farm_scene)

func _on_quit_button_pressed() -> void:
	get_tree().quit()
