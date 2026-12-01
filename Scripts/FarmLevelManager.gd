extends Node2D

@onready var farmland: TileMapLayer = %Farmland

var crop_scene = preload("res://Scenes/Crop.tscn")


func _ready() -> void:
	spawn_crops_on_tiles()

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
			
		
