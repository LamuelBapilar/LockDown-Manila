extends Node2D

@onready var spawn: Node2D = $spawn
var AswangScene := preload("res://Aswang/aswang.tscn") 
var AswangSpawned: int= 0

func _ready():
	randomize()  # para gumana ang randomness

func _on_spawn_timer_timeout() -> void:
	AswangSpawned += 1
	print("Aswang: " + str(AswangSpawned))
	var new_aswang = AswangScene.instantiate()
	var offset = Vector2(
		randf_range(-50, 50),  # X offset
		randf_range(-30, 30)   # Y offset
	)
	new_aswang.global_position = spawn.global_position + offset
	add_child(new_aswang)
