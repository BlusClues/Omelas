extends Node2D

@onready var sprite = $CharacterBody2D/AnimatedSprite2D

func _ready() -> void:
	GameManager.child_falls.connect(_on_dungeonHUD_child_falls)
	
	if GameManager.child_fell == true:
		sprite.play("fall")

# make child fall after interaction
func _on_dungeonHUD_child_falls() -> void:
	if GameManager.child_fell == false:
		sprite.play("fall")

	GameManager.child_fell = true