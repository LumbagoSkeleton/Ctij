extends TileMapLayer

func _ready():
	for x in range(-20,20):
		for y in range(-20,20):
			var coords = Vector2(x,y)
			var object = get_cell_tile_data(coords)
			if object != null:
				object.z_index = y
