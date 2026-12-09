extends CharacterBody2D

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var dungeon_scene = "res://Scenes/Levels/Dungeon.tscn"
@onready var farm_scene = "res://Scenes/Levels/Farm.tscn"

@export var speed: float = 200.0

var on_harvestable_crop = false
var currently_harvesting = false
var current_crop_id = 0
var last_direction = "down"
var crop_count = 0
var bread_count = 0
var is_furnace_in_range = false
var is_npc_in_range = false
var is_entrance_in_range = false
var is_bed_in_range = false
var is_leave_in_range = false
var is_child_in_range = false
var is_dad_in_range = false
var is_sign_in_range = false
var current_scene_path
var current_npc_id = -1


func _ready() -> void:
	# connect signals to game manager
	GameManager.attempt_harvest.connect(_on_crop_attempt_harvest)
	GameManager.left_crop_range.connect(_on_crop_left_range)
	GameManager.in_furnace_range.connect(_on_furnace_in_range)
	GameManager.out_furnace_range.connect(_on_furnace_out_range)
	GameManager.in_npc_range.connect(_on_npc_in_range)
	GameManager.out_npc_range.connect(_on_npc_out_range)
	GameManager.in_entrance_range.connect(_on_entrance_in_range)
	GameManager.out_entrance_range.connect(_on_entrance_out_range)
	GameManager.in_bed_range.connect(_on_bed_in_range)
	GameManager.out_bed_range.connect(_on_bed_out_range)
	GameManager.in_leave_range.connect(_on_leave_in_range)
	GameManager.in_child_range.connect(_on_child_in_range)
	GameManager.out_child_range.connect(_on_child_out_range)
	GameManager.in_dad_range.connect(_on_dad_in_range)
	GameManager.out_dad_range.connect(_on_dad_out_range)
	GameManager.in_sign_range.connect(_on_sign_in_range)
	GameManager.out_sign_range.connect(_on_sign_out_range)

	crop_count = GameManager.wheat_amount
	bread_count = GameManager.bread_amount
	GameManager.update_crop_amount.emit(crop_count)
	GameManager.update_bread_amount.emit(bread_count)
	
	sprite.animation_finished.connect(_on_animation_finished)
	current_scene_path = get_tree().current_scene.scene_file_path

func _unhandled_input(event: InputEvent) -> void:
	# do action when harvest button is clicked
	if event.is_action_pressed("harvest"):
		# harvest crops
		if on_harvestable_crop and !currently_harvesting:
			currently_harvesting = true
			sprite.play("harvest_" + last_direction)
			
			GameManager.was_harvested.emit(current_crop_id)
			crop_count += 1
			GameManager.wheat_amount = crop_count
			GameManager.update_crop_amount.emit(crop_count)
		
		# cook bread
		if is_furnace_in_range and crop_count >= 1:
			bread_count += 1
			crop_count -= 1
			GameManager.wheat_amount = crop_count
			GameManager.bread_amount = bread_count
			GameManager.update_crop_amount.emit(crop_count)
			GameManager.update_bread_amount.emit(bread_count)
		
		# interact with the npc	
		if is_npc_in_range:
			if not GameManager.dialogue_showing:
				if bread_count >= 1 and !GameManager.fed_npcs.has(current_npc_id):
					bread_count -= 1
					GameManager.bread_amount = bread_count
					GameManager.fed_npcs.append(current_npc_id)
					GameManager.update_bread_amount.emit(bread_count)
					GameManager.bread_given_to_npc.emit(current_npc_id)
				else:
					GameManager.player_missing_bread.emit()
				GameManager.interacted_with_npc.emit(current_npc_id)
			else:
				GameManager.finished_dialogue.emit()
			
		# interact with entrance
		if is_entrance_in_range and GameManager.day_count >= 3:
			if current_scene_path == dungeon_scene:
				GameManager.coming_from_dungeon = true
				get_tree().change_scene_to_file(farm_scene)
				GameManager.first_left_dungeon = true
			elif current_scene_path == farm_scene:
				get_tree().change_scene_to_file(dungeon_scene)
				
		# interact with bed
		if is_bed_in_range:
			GameManager.day_count += 1
			GameManager.is_day_starting = true
			get_tree().reload_current_scene()
		
		# advance dialogue when first entering dungeon
		if current_scene_path == dungeon_scene:
			GameManager.advance_dialogue.emit()
		
		# interact with child
		if is_child_in_range:
			if not GameManager.dialogue_showing:
				GameManager.interacted_with_child.emit()
			else:
				GameManager.finished_dialogue.emit()
		
		# interact with dad
		if is_dad_in_range:
			if not GameManager.dialogue_showing:
				GameManager.interacted_with_dad.emit()
			else:
				GameManager.finished_dialogue.emit()
		
		# interact with sign
		if is_sign_in_range:
			if not GameManager.dialogue_showing:
				GameManager.interacted_with_sign.emit()
			else:
				GameManager.finished_dialogue.emit()
		
func _physics_process(delta: float) -> void:
	if currently_harvesting:
		velocity = Vector2.ZERO
		move_and_slide()
		return	
	
	# Get input direction (-1, 0, or 1 for each axis)
	var input_vector := Vector2.ZERO

	input_vector.x = Input.get_action_strength("right") - Input.get_action_strength("left")
	input_vector.y = Input.get_action_strength("down") - Input.get_action_strength("up")

	# Normalize the vector so diagonal movement isn't faster
	input_vector = input_vector.normalized()
	
	# change animation
	if input_vector == Vector2.ZERO:
		sprite.play("idle_" + last_direction)
	else:
		if input_vector.x > 0:
			last_direction = "left"
			sprite.flip_h = true
			sprite.play("walk_" + last_direction)
		elif input_vector.x < 0:
			last_direction = "left"
			sprite.flip_h = false
			sprite.play("walk_" + last_direction)
		elif input_vector.y < 0:
			last_direction = "up"
			sprite.flip_h = false
			sprite.play("walk_" + last_direction)
		elif input_vector.y > 0:
			last_direction = "down"
			sprite.flip_h = false
			sprite.play("walk_" + last_direction)
	
	# Apply velocity and move
	velocity = input_vector * speed
	move_and_slide()


# check if the player is within range of the crop
func _on_crop_attempt_harvest(current_id: int) -> void:
	on_harvestable_crop = true
	current_crop_id = current_id
	
func _on_crop_left_range() -> void:
	on_harvestable_crop = false


# check if the current animation is finished so then it doesnt get overriden
func _on_animation_finished() -> void:
	if sprite.animation.begins_with("harvest_"):
		currently_harvesting = false


# check if the furnace is in range
func _on_furnace_in_range() -> void:
	is_furnace_in_range = true

func _on_furnace_out_range() -> void:
	is_furnace_in_range = false


# check if the npc is within range
func _on_npc_in_range(npc_id: int) -> void:
	is_npc_in_range = true
	current_npc_id = npc_id
	
func _on_npc_out_range(npc_id: int) -> void:
	if current_npc_id == npc_id:
		is_npc_in_range = false
		current_npc_id = -1
		if GameManager.dialogue_showing:
			GameManager.finished_dialogue.emit()


# check if the entrance is within range
func _on_entrance_in_range() -> void:
	is_entrance_in_range = true

func _on_entrance_out_range() -> void:
	is_entrance_in_range = false
	

# check if the bed is within range
func _on_bed_in_range() -> void:
	is_bed_in_range = true

func _on_bed_out_range() -> void:
	is_bed_in_range = false
	

# check if the leave trigger is in range
func _on_leave_in_range() -> void:
	GameManager.player_making_leave_choice.emit()
	get_tree().paused = true
	
# check if the child is in range
func _on_child_in_range() -> void:
	is_child_in_range = true

func _on_child_out_range() -> void:
	is_child_in_range = false
	if GameManager.dialogue_showing:
		GameManager.finished_dialogue.emit()

# check if dad is in range
func _on_dad_in_range() -> void:
	is_dad_in_range = true
	
func _on_dad_out_range() -> void:
	is_dad_in_range = false
	if GameManager.dialogue_showing:
		GameManager.finished_dialogue.emit()

func _on_sign_in_range() -> void:
	is_sign_in_range = true
	GameManager.spawn_key_indicator.emit()

func _on_sign_out_range() -> void:
	is_sign_in_range = false
	if GameManager.dialogue_showing:
		GameManager.finished_dialogue.emit()
