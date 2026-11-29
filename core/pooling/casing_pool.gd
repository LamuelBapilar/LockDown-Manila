extends Node2D

@export var Casing: PackedScene = preload("res://projectiles/casing/Casing.tscn")
@export var Shell: PackedScene = preload("res://projectiles/shell/Shells.tscn")
@export var casing_pool_size: int = 250
@export var shell_pool_size: int = 70
var casing_pool: Array = []
var shell_pool: Array = []

func _ready() -> void:
	for i in range(casing_pool_size):
		var casing_scene = Casing.instantiate()
		casing_scene.visible = false
		casing_scene.set_physics_process(false)
		add_child(casing_scene)
		casing_pool.append(casing_scene)
	
	for l in range(shell_pool_size):
		var shell_scene = Shell.instantiate()
		shell_scene.visible = false
		shell_scene.set_physics_process(false)
		add_child(shell_scene)
		shell_pool.append(shell_scene)


func get_casing() -> Node2D:
	for casing_scene in casing_pool:
		if !casing_scene.visible: # ibig sabihin inactive siya
			return casing_scene
	return null # kung puno lahat, wala ibabalik


func get_shell() -> Node2D:
	for shell_scene in shell_pool:
		if !shell_scene.visible: # ibig sabihin inactive siya
			return shell_scene
	return null # kung puno lahat, wala ibabalik
