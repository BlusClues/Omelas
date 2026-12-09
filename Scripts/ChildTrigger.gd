extends Interactable


# check if the player is in range
func _on_area_2d_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		can_interact(body)
		GameManager.in_child_range.emit()

func _on_area_2d_body_exited(body: Node2D) -> void:
	if body.is_in_group("player"):
		cannot_interact(body)
		GameManager.out_child_range.emit()
