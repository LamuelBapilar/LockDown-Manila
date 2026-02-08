extends Node2D

@onready var spawn1: Node2D = $spawn1
@onready var spawn2: Node2D = $spawn2
@onready var spawn3: Node2D = $spawn3
@onready var spawn4: Node2D = $spawn4
@onready var spawn5: Node2D = $spawn5
@onready var spawn6: Node2D = $spawn6
@onready var spawn7: Node2D = $spawn7
@onready var spawn8: Node2D = $spawn8
@onready var spawn9: Node2D = $spawn9
@onready var spawn10: Node2D = $spawn10
@onready var spawn11: Node2D = $spawn11
@onready var spawn12: Node2D = $spawn12

@onready var spawn1timer: Timer = $"spawn1/Spawn Timer"
@onready var spawn2timer: Timer = $"spawn2/Spawn Timer2"
@onready var spawn3timer: Timer = $"spawn3/Spawn Timer3"
@onready var spawn4timer: Timer = $"spawn4/Spawn Timer4"
@onready var spawn5timer: Timer = $"spawn5/Spawn Timer5"
@onready var spawn6timer: Timer = $"spawn6/Spawn Timer6"
@onready var spawn7timer: Timer = $"spawn7/Spawn Timer7"
@onready var spawn8timer: Timer = $"spawn8/Spawn Timer8"
@onready var spawn9timer: Timer = $"spawn9/Spawn Timer9"
@onready var spawn10timer: Timer = $"spawn10/Spawn Timer10"
@onready var spawn11timer: Timer = $"spawn11/Spawn Timer11"
@onready var spawn12timer: Timer = $"spawn12/Spawn Timer12"


var DuckScene := preload("res://Enemies/Duck/Duck.tscn") 
var AswangScene := preload("res://Enemies/Ghoul/ghoul.tscn") 
var PreacherScene := preload("res://Enemies/Cultist/Cultist.tscn") 
var AswangSpawned: int= 0
var alive_ghouls_allowed: int = 40
var alive_ghouls: int = clamp(0, 0, alive_ghouls_allowed)
@export var Allowed = false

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


func _on_spawn_timer_7_timeout() -> void:
	spawn_enemy(spawn7)


func _on_spawn_timer_8_timeout() -> void:
	spawn_enemy(spawn8)


func _on_spawn_timer_9_timeout() -> void:
	spawn_enemy(spawn9)


func _on_spawn_timer_10_timeout() -> void:
	spawn_enemy(spawn10)


func _on_spawn_timer_11_timeout() -> void:
	spawn_enemy(spawn11)


func _on_spawn_timer_12_timeout() -> void:
	spawn_enemy(spawn12)


func spawn_enemy(spawn: Node2D):
	var randnum = randi_range(1, 10)
	var target_spawn = spawn
	var new_mob
	
	if alive_ghouls <= alive_ghouls_allowed and Allowed:
		AswangSpawned += 1
		alive_ghouls += 1
		
		if randnum >= 9:
			new_mob = DuckScene.instantiate()
		elif randnum >= 6:
			new_mob = PreacherScene.instantiate()
		else:
			new_mob = AswangScene.instantiate()
		
		var offset = Vector2(
			randf_range(-50, 50),  # X offset
			randf_range(-30, 30)   # Y offset
		)
		new_mob.global_position = target_spawn.global_position + offset
		add_child(new_mob)

func _on_town_area_body_entered(body: Node2D) -> void:
	print("Town Area")
	if body.name == "Player":
		spawn1timer.start()
		spawn2timer.start()
		spawn3timer.start()
		spawn4timer.start()
		spawn5timer.start()
		spawn6timer.start()
		spawn7timer.stop()
		spawn8timer.stop()
		spawn9timer.stop()
		spawn10timer.stop()
		spawn11timer.stop()
		spawn12timer.stop()
		print("Town Area Entered")


func _on_parking_area_body_entered(body: Node2D) -> void:
	print("Parking Area")
	if body.name == "Player":
		spawn1timer.stop()
		spawn2timer.stop()
		spawn3timer.start()
		spawn4timer.start()
		spawn5timer.start()
		spawn6timer.stop()
		spawn7timer.start()
		spawn8timer.start()
		spawn9timer.start()
		spawn10timer.start()
		spawn11timer.start()
		spawn12timer.start()
		print("Parking Area Entered")


func _on_refugee_camp_body_entered(body: Node2D) -> void:
	print("Refugee Camp")
	if body.name == "Player":
		spawn1timer.stop()
		spawn2timer.stop()
		spawn3timer.start()
		spawn4timer.stop()
		spawn5timer.start()
		spawn6timer.stop()
		spawn7timer.start()
		spawn8timer.start()
		spawn9timer.start()
		spawn10timer.start()
		spawn11timer.start()
		spawn12timer.start()
		print("Refugee Camp Entered")
