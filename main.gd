extends Node2D

@onready var spawn1: Node2D = $spawn
@onready var spawn2: Node2D = $spawn2
@onready var spawn3: Node2D = $spawn3
var AswangScene := preload("res://Enemies/Ghoul/ghoul.tscn") 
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
	new_aswang.global_position = spawn1.global_position + offset
	add_child(new_aswang)


func _on_spawn_timer_2_timeout() -> void:
	AswangSpawned += 1
	print("Aswang: " + str(AswangSpawned))
	var new_aswang = AswangScene.instantiate()
	var offset = Vector2(
		randf_range(-50, 50),  # X offset
		randf_range(-30, 30)   # Y offset
	)
	new_aswang.global_position = spawn2.global_position + offset
	add_child(new_aswang)


func _on_spawn_timer_3_timeout() -> void:
	AswangSpawned += 1
	print("Aswang: " + str(AswangSpawned))
	var new_aswang = AswangScene.instantiate()
	var offset = Vector2(
		randf_range(-50, 50),  # X offset
		randf_range(-30, 30)   # Y offset
	)
	new_aswang.global_position = spawn3.global_position + offset
	add_child(new_aswang)
