extends Interactable

@onready var sprite: AnimatedSprite2D = $StaticBody2D/AnimatedSprite2D


func _ready() -> void:
	sprite.play("idle")


func _on_area_2d_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		can_interact(body)
		GameManager.in_furnace_range.emit()


func _on_area_2d_body_exited(body: Node2D) -> void:
	if body.is_in_group("player"):
		cannot_interact(body)
		GameManager.out_furnace_range.emit()
