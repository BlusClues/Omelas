extends Node2D

@onready var sprite: AnimatedSprite2D = $CharacterBody2D/AnimatedSprite2D
@onready var speech_bubble = $SpeechBubble

@export var id = 0

var gave_bread = false

# play animation initially
func _ready() -> void:
	sprite.play("idle")
	speech_bubble.visible = true
	
	GameManager.interacted_with_npc.connect(_on_player_interacted_with_npc)
	GameManager.finished_dialogue.connect(_on_player_finished_dialogue)
	GameManager.bread_given_to_npc.connect(_on_player_bread_given)

# check if the player is in range
func _on_area_2d_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		GameManager.in_npc_range.emit(id)

func _on_area_2d_body_exited(body: Node2D) -> void:
	if body.is_in_group("player"):
		GameManager.out_npc_range.emit(id)

# check if the player has interacted with the npc
func _on_player_interacted_with_npc(target_id: int) -> void:
	if target_id == id:
		print("interacted with npc")
		speech_bubble.visible = false

# check if the player has finished dialogue
func _on_player_finished_dialogue() -> void:
	if not gave_bread:
		speech_bubble.visible = true

# check if the player gave bread to npc
func _on_player_bread_given(target_id: int) -> void:
	if target_id == id:
		gave_bread = true
		speech_bubble.visible = false