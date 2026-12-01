extends Node2D


# check if the player is in range
func _on_area_2d_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		GameManager.in_entrance_range.emit()

func _on_area_2d_body_exited(body: Node2D) -> void:
	if body.is_in_group("player"):
		GameManager.out_entrance_range.emit()
