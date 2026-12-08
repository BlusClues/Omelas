extends Node2D

@onready var farmland: TileMapLayer = %Farmland
@onready var blockers: TileMapLayer = %Blockers
@onready var player = $"../Player"
@onready var dungeon_exit_spawn = $"../RespawnLocation"
@onready var dad = $"../Dad"

var crop_scene = preload("res://Scenes/Crop.tscn")


func _ready() -> void:
	spawn_crops_on_tiles()
	GameManager.remove_blockers.connect(_on_HUD_remove_blockers)
	
	dad.visible = false
	
	if GameManager.coming_from_dungeon:
		player.global_position = dungeon_exit_spawn.global_position
		GameManager.coming_from_dungeon = false
		GameManager.remove_blockers.emit()

# spawn crops on farmable tiles
func spawn_crops_on_tiles() -> void:
	var used_cells = farmland.get_used_cells()
	var current_id = 0
	
	for cell_pos in used_cells:
		# create crop
		var crop = crop_scene.instantiate()
		add_child(crop)
		
		# move its position
		var local_pos = farmland.map_to_local(cell_pos)
		var global_pos = farmland.to_global(local_pos)
		crop.global_position = global_pos
		
		# set it to have a unique id
		if "id" in crop:
			crop.id = current_id
			current_id += 1
			
# Make blockers invisible if past day 3		
func _on_HUD_remove_blockers() -> void:
	blockers.enabled = false
	dad.visible = true
