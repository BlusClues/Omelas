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
var current_scene_path 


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
	
	sprite.animation_finished.connect(_on_animation_finished)
	current_scene_path = get_tree().current_scene.scene_file_path

func _unhandled_input(event: InputEvent) -> void:
	# do action when harvest button is clicked
	if event.is_action_pressed("harvest"):
		# harvest crops
		if on_harvestable_crop and !currently_harvesting:
			currently_harvesting = true
			sprite.play("harvest_" + last_direction)
			
			print("this crop has been harvested")
			GameManager.was_harvested.emit(current_crop_id)
			crop_count += 1
			GameManager.update_crop_amount.emit(crop_count)
		
		# cook bread
		if is_furnace_in_range and crop_count >= 1:
			print("cooking")
			bread_count += 1
			crop_count -= 1
			GameManager.update_crop_amount.emit(crop_count)
			GameManager.update_bread_amount.emit(bread_count)
		
		# interact with the npc
		if is_npc_in_range and bread_count >= 1:
			print("giving bread")
			bread_count -= 1
			GameManager.update_bread_amount.emit(bread_count)
			
		# interact with entrance
		if is_entrance_in_range:
			print("entering dungeon")
			if current_scene_path == dungeon_scene:
				get_tree().change_scene_to_file(farm_scene)
			elif current_scene_path == farm_scene:
				get_tree().change_scene_to_file(dungeon_scene)
			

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
	print("furnace in range")
	is_furnace_in_range = true

func _on_furnace_out_range() -> void:
	print("furnace out range")
	is_furnace_in_range = false


# check if the npc is within range
func _on_npc_in_range() -> void:
	print("npc in range")
	is_npc_in_range = true
	
func _on_npc_out_range() -> void:
	print("npc out range")
	is_npc_in_range = false


# check if the entrance is within range
func _on_entrance_in_range() -> void:
	# print("entered dungeon")
	is_entrance_in_range = true

func _on_entrance_out_range() -> void:
	# print("exited dungeon")
	is_entrance_in_range = false
