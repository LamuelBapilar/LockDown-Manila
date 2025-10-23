extends Node2D

@onready var spawn1: Node2D = $spawn1
@onready var spawn2: Node2D = $spawn2
@onready var spawn3: Node2D = $spawn3
@onready var spawn4: Node2D = $spawn4
@onready var spawn5: Node2D = $spawn5
@onready var spawn6: Node2D = $spawn6

var AswangScene := preload("res://Enemies/Ghoul/ghoul.tscn") 
var AswangSpawned: int= 0
var alive_ghouls_allowed: int = 40
var alive_ghouls: int = clamp(0, 0, alive_ghouls_allowed)

func _ready():
	randomize()  # para gumana ang randomness


func _on_spawn_timer_timeout() -> void:
	spawn_enemy(spawn1)

func _on_spawn_timer_2_timeout() -> void:
	spawn_enemy(spawn2)


func _on_spawn_timer_3_timeout() -> void:
	spawn_enemy(spawn3)


func _on_spawn_timer_4_timeout() -> void:
	spawn_enemy(spawn4)


func _on_spawn_timer_5_timeout() -> void:
	spawn_enemy(spawn5)


func _on_spawn_timer_6_timeout() -> void:
	spawn_enemy(spawn6)


func spawn_enemy(spawn: Node2D):
	var target_spawn = spawn
	
	if alive_ghouls <= alive_ghouls_allowed:
		AswangSpawned += 1
		alive_ghouls += 1
		var new_aswang = AswangScene.instantiate()
		var offset = Vector2(
			randf_range(-50, 50),  # X offset
			randf_range(-30, 30)   # Y offset
		)
		new_aswang.global_position = target_spawn.global_position + offset
		add_child(new_aswang)
