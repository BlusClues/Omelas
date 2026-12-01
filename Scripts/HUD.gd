extends Node2D

@onready var crop_label = $CanvasLayer/CropPanel/CropLabel
@onready var bread_label = $CanvasLayer/Panel/BreadLabel

var current_crop_count = 0
var current_bread_count = 0

func _ready() -> void:
	GameManager.update_crop_amount.connect(_on_player_update_crop_amount)
	GameManager.update_bread_amount.connect(_on_player_update_bread_amount)
	crop_label.text = str(current_crop_count)
	bread_label.text = str(current_bread_count)

# update the label with the correct crop amount
func _on_player_update_crop_amount(current_crop_amount: int) -> void:
	current_crop_count = current_crop_amount
	crop_label.text = str(current_crop_count)

# update the label with the correct bread amount
func _on_player_update_bread_amount(current_bread_amount: int) -> void:
	current_bread_count = current_bread_amount
	bread_label.text = str(current_bread_count)
