extends Node2D

@export var id = 0

var was_harvested = false
var checked = false


func _ready() -> void:
	# connect signals to game manager
	GameManager.was_harvested.connect(_on_player_was_harvested)


func _process(delta: float) -> void:
	# for debugging. probs change later
	if was_harvested and !checked:
		print("This is done")
		checked = true
		self.queue_free()


# check if the player is in range of the crop
func _on_area_2d_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		print("Harvesting crop")
		if !was_harvested:
			GameManager.attempt_harvest.emit(id)

func _on_area_2d_body_exited(body: Node2D) -> void:
	if body.is_in_group("player"):
		GameManager.left_crop_range.emit()


# player has harvested the crop	
func _on_player_was_harvested(current_id: int) -> void:
	if current_id == id:
		was_harvested = true

