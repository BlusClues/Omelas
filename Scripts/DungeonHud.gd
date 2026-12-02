extends Node2D

@onready var start_panel = $CanvasLayer/StartingPanel
@onready var child_panel = $CanvasLayer/ChildPanel


func _ready() -> void:
	start_panel.visible = true
	child_panel.visible = false
	GameManager.advance_dialogue.connect(_on_player_advance_dialogue)
	GameManager.interacted_with_child.connect(_on_player_interacted_with_child)
	GameManager.finished_dialogue.connect(_on_player_finished_dialogue)

# advance starting dialogue
func _on_player_advance_dialogue() -> void:
	start_panel.visible = false

# open child interaction dialogue
func _on_player_interacted_with_child() -> void:
	child_panel.visible = true
	GameManager.dialogue_showing = true

# Close dialogue when the player is finished
func _on_player_finished_dialogue() -> void:
	child_panel.visible = false
	GameManager.dialogue_showing = false
	GameManager.child_falls.emit()
	