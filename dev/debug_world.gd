extends Node2D

var DuckScene := preload("res://entities/enemies/duck/Duck.tscn") 
var AswangScene := preload("res://entities/enemies/ghoul/ghoul.tscn") 
var PreacherScene := preload("res://entities/enemies/cultist/Cultist.tscn") 
var AswangSpawned: int= 0
var alive_ghouls_allowed: int = 40
var alive_ghouls: int = clamp(0, 0, alive_ghouls_allowed)

# Spawns
@onready var spawn1: Node2D = $spawn1

func spawn_enemy(spawn: Node2D):
	
	
	# instantiate the proper scene
	var new_mob: Node2D
	new_mob = AswangScene.instantiate()
	print("Spawned Ghoul Total: ", alive_ghouls)
	
	# random offset around spawn point
	var offset = Vector2(
		randf_range(-50, 50),
		randf_range(-30, 30)
	)
	new_mob.global_position = spawn.global_position + offset
	
	# add to scene
	add_child(new_mob)
	
	# increment counters
	AswangSpawned += 1  # optional, track total spawned
	alive_ghouls += 1

func _on_spawn_timer_timeout() -> void:
	if alive_ghouls <= alive_ghouls_allowed:
		spawn_enemy(spawn1)
