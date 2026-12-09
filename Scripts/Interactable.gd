class_name Interactable
extends Node2D

@onready var key_indicator = preload("res://Scenes/KeyIndicator.tscn")

var new_indicator

func can_interact(player: CharacterBody2D) -> void:
	new_indicator = key_indicator.instantiate()
	add_child(new_indicator)
	
func cannot_interact(player: CharacterBody2D) -> void:
	new_indicator.queue_free()
	
