extends TileMapLayer
@onready var floor = $"."
@onready var wall = $"../Wall"
@onready var notifier = $VisibleOnScreenNotifier2D

func _use_tile_data_runtime_update(coords: Vector2i) -> bool:
	if coords in wall.get_used_cells_by_id(0):
		return true
	return false

func _tile_data_runtime_update(coords: Vector2i, tile_data: TileData) -> void:
	if coords in wall.get_used_cells_by_id(0):
		tile_data.set_navigation_polygon(0, null)



func _on_visible_on_screen_notifier_2d_screen_entered() -> void:
	pass


func _on_visible_on_screen_notifier_2d_screen_exited() -> void:
	pass
