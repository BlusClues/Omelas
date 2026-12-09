extends Node2D

@onready var json_file = "res://Scripts/Days.json"
@onready var crop_label = $CanvasLayer/CropPanel/CropLabel
@onready var bread_label = $CanvasLayer/BreadPanel/BreadLabel
@onready var day_start_label = $CanvasLayer/DayStartPanel
@onready var crop_panel = $CanvasLayer/CropPanel
@onready var bread_panel = $CanvasLayer/BreadPanel
@onready var day_label = $CanvasLayer/DayStartPanel/DayLabel
@onready var dialogue_panel = $CanvasLayer/DialoguePanel
@onready var dialogue_label = $CanvasLayer/DialoguePanel/DialogueLabel
@onready var description_label = $CanvasLayer/DayStartPanel/DescriptionLabel
@onready var leave_panel = $CanvasLayer/LeavePanel
@onready var gameover_panel = $CanvasLayer/GameoverPanel
@onready var dad_panel = $CanvasLayer/DadPanel
@onready var dad_label = $CanvasLayer/DadPanel/DadLabel
@onready var sign_panel = $CanvasLayer/SignPanel

var current_crop_count = 0
var current_bread_count = 0
var day_data
var day_library = {}

var citizen_hungry_msg1 = "Citizen: Oh man, I would love to have some bread right now!"
var citizen_hungry_msg2 = "Citizen: My stomach is growling louder than a bat in a cave!"
var citizen_hungry_msg3 = "Citizen: Please, just a little bread. I'm running on empty here!"
var citizen_hungry_msg4 = "Citizen: Even a single loaf would turn this whole day around."
var citizen_hungry_msg5 = "Citizen: Fresh bread sounds like a dream right now."

var citizen_thanks_msg1 = "Citizen: Thank you for the bread, this is going to taste so good!"
var citizen_thanks_msg2 = "Citizen: Oh man, you're the best. Thank you!"
var citizen_thanks_msg3 = "Citizen: You're a lifesaver! Smells warm right out of the oven."
var citizen_thanks_msg4 = "Citizen: Thank you kindly! Nobody goes hungry on your watch."
var citizen_thanks_msg5 = "Citizen: Yay, bread! Thank you so much!"

var dad_before_dungeon_msg = "Dad: Come down here with me for a moment. There is something you need to see."
var dad_after_dungeon_msg = "Dad: Unfortunately, that is what must be in order for us to live in this utopia. Without it this land would be in chaos."

var citizen_thanks_messages = [citizen_thanks_msg1, citizen_thanks_msg2, citizen_thanks_msg3, citizen_thanks_msg4, citizen_thanks_msg5]
var citizen_hungry_messages = [citizen_hungry_msg1, citizen_hungry_msg2, citizen_hungry_msg3, citizen_hungry_msg4, citizen_hungry_msg5]

func _ready() -> void:
	GameManager.update_crop_amount.connect(_on_player_update_crop_amount)
	GameManager.update_bread_amount.connect(_on_player_update_bread_amount)
	GameManager.interacted_with_npc.connect(_on_player_interacted_with_npc)
	GameManager.interacted_with_dad.connect(_on_player_interacted_with_dad)
	GameManager.finished_dialogue.connect(_on_player_finished_dialogue)
	GameManager.player_making_leave_choice.connect(_on_player_make_leave_choice)
	GameManager.interacted_with_sign.connect(_on_player_interacted_with_sign)
	crop_label.text = str(current_crop_count)
	bread_label.text = str(current_bread_count)
	dialogue_label.text = citizen_hungry_messages[randi_range(0, 4)]
	dad_label.text = dad_before_dungeon_msg

	dialogue_panel.visible = false
	leave_panel.visible = false
	gameover_panel.visible = false
	dad_panel.visible = false
	sign_panel.visible = false
	
	day_data = load_json_file(json_file)
	for day in day_data["days"]:
		var id = int(day["day"])
		day_library[id] = day
	
	# initially make the day start screen show and others not visible
	if GameManager.is_day_starting == true:
		get_tree().paused = true
		crop_panel.visible = false
		bread_panel.visible = false
		day_start_label.visible = true
		leave_panel.visible = false
		gameover_panel.visible = false
		dad_panel.visible = false
		sign_panel.visible = false
		update_day()


#read json file and return contents
func load_json_file(path: String):
	if not FileAccess.file_exists(path):
		return null

	var file = FileAccess.open(path, FileAccess.READ)
	var content = file.get_as_text()
	file.close()

	var data = JSON.parse_string(content)
	return data


# update the data for the day
func update_day():
	if GameManager.day_count <= 4:
		day_label.text = "Day " + str(GameManager.day_count)
		var day_info = day_library[GameManager.day_count]
		description_label.text = day_info["description"]
	else:
		day_label.text = "Day " + str(GameManager.day_count)
		var day_info = day_library[4]
		description_label.text = day_info["description"]
		
	GameManager.fed_npcs.clear()
	
	if GameManager.day_count >= 3:
		GameManager.remove_blockers.emit()
		dad_label.text = dad_after_dungeon_msg

# update the label with the correct crop amount
func _on_player_update_crop_amount(current_crop_amount: int) -> void:
	current_crop_count = current_crop_amount
	crop_label.text = str(current_crop_count)

# update the label with the correct bread amount
func _on_player_update_bread_amount(current_bread_amount: int) -> void:
	current_bread_count = current_bread_amount
	bread_label.text = str(current_bread_count)
	# dialogue_label.text = citizen_thanks_messages[randi_range(0, 4)]

# show dialogue when interacting with npcs
func _on_player_interacted_with_npc(npc_id: int) -> void:
	if GameManager.fed_npcs.has(npc_id):
		dialogue_label.text = citizen_thanks_messages[randi_range(0, citizen_thanks_messages.size() - 1)]
	else:
		dialogue_label.text = citizen_hungry_messages[randi_range(0, citizen_hungry_messages.size() - 1)]
	dialogue_panel.visible = true
	GameManager.dialogue_showing = true

# Close dialogue when the player is finished
func _on_player_finished_dialogue() -> void:
	dialogue_panel.visible = false
	dad_panel.visible = false
	sign_panel.visible = false
	GameManager.dialogue_showing = false

# what happens when you press wake up button
func _on_wake_button_pressed() -> void:
	get_tree().paused = false
	GameManager.is_day_starting = false
	crop_panel.visible = true
	bread_panel.visible = true
	day_start_label.visible = false
	leave_panel.visible = false
	gameover_panel.visible = false
	dad_panel.visible = false
	sign_panel.visible = false

# check what the player decided to do
func _on_yes_button_pressed() -> void:
	leave_panel.visible = false
	gameover_panel.visible = true

func _on_no_button_pressed() -> void:
	leave_panel.visible = false
	get_tree().paused = false

# Check if the player is trying to make choice to leave
func _on_player_make_leave_choice() -> void:
	leave_panel.visible = true

# Check if quit button was pressed
func _on_quit_button_pressed() -> void:
	get_tree().quit()

# check if interacting with dad
func _on_player_interacted_with_dad() -> void:
	GameManager.dialogue_showing = true
	dad_panel.visible = true
	
	if GameManager.first_left_dungeon == true:
		dad_label.text = dad_after_dungeon_msg
	else:
		dad_label.text = dad_before_dungeon_msg

# check if interacting with sign
func _on_player_interacted_with_sign() -> void:
	GameManager.dialogue_showing = true
	sign_panel.visible = true