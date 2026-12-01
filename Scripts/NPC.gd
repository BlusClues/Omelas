extends Node2D

@onready var sprite: AnimatedSprite2D = $CharacterBody2D/AnimatedSprite2D

# play animation initially
func _ready() -> void:
	sprite.play("idle")


# check if the player is in range
func _on_area_2d_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		GameManager.in_npc_range.emit()

func _on_area_2d_body_exited(body: Node2D) -> void:
	if body.is_in_group("player"):
		GameManager.out_npc_range.emit()
