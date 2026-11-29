extends Node2D

@export var bullet: PackedScene = preload("res://projectiles/bullet/bullet.tscn")
@export var pool_size: int = 200
var bullets_pool: Array = []

func _ready() -> void:
	for i in pool_size:
		var bullet_scene = bullet.instantiate()
		bullet_scene.visible = false
		bullet_scene.set_process(false)
		add_child(bullet_scene)
		bullets_pool.append(bullet_scene)


func get_bullet() -> Node2D:
	for bullet_scene in bullets_pool:
		if !bullet_scene.visible: # ibig sabihin inactive siya
			return bullet_scene
	return null # kung puno lahat, wala ibabalik
