extends Node2D

@onready var player: CharacterBody2D = $"../Player"
@onready var pathfind: NavigationAgent2D = $NavigationAgent2D

@export var nav_timout: float =  200

var shared_pathfind: Array[Vector2] = [] 
var nav_timer: float = clampf(nav_timout, 0.0, nav_timout)

func _ready() -> void:
	if player:
		pathfind.target_position = player.global_position

func _process(delta: float) -> void:
	nav_timer -= delta 
	
	if nav_timer <= 0.0:
		print("timed_out")
		nav_timer = nav_timout * randf_range(1.0, 1.5)
		
		if pathfind.target_position != player.global_position:
			pathfind.target_position = player.global_position
			var next_point = pathfind.get_next_path_position()
		
		if !pathfind.is_navigation_finished():
			shared_pathfind.clear()
			var path: PackedVector2Array = pathfind.get_current_navigation_path()
			for p in path:
				shared_pathfind.append(p)
