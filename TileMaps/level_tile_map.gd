class_name LevelTileMap
extends TileMapLayer


func _ready():
	LevelManager.change_tilemap_bounds(get_tilemap_bounds())


func get_tilemap_bounds() -> Array[Vector2]: # -> bounds
	var bounds: Array[Vector2] = []
	bounds.append(Vector2(get_used_rect().position * tile_set.tile_size))
	bounds.append(Vector2(get_used_rect().end * tile_set.tile_size))

	return bounds
