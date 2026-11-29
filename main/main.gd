extends Node2D

@onready var Player_hud: CanvasLayer = get_node_or_null("Player/HUD")

# Wave manager
@onready var wavemanager: Node2D = $Waves
@onready var wavestarter: Timer = $WaveTimer
@onready var wavemonitor: Timer = $WaveMonitor
@onready var mobcounter: Area2D = $MobCounter
@onready var wavebell: AudioStreamPlayer2D = $WaveSFX

# Spawns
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

#Spawn Timer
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


var DuckScene := preload("res://entities/enemies/duck/Duck.tscn") 
var AswangScene := preload("res://entities/enemies/ghoul/ghoul.tscn") 
var PreacherScene := preload("res://entities/enemies/cultist/Cultist.tscn") 
var AswangSpawned: int= 0
var alive_ghouls_allowed: int = 40
var alive_ghouls: int = clamp(0, 0, alive_ghouls_allowed)

# Enemies allowed for the current wave
var players = []
var enemy_pool := {}
var available_enemy := []

@export var Allowed = true
@export var isGameStarted = false

func _ready():
	randomize()  # para gumana ang randomness
	wavemonitor.start()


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



func loadwave():
	var wave_data = wavemanager.get_wave_data(null)
	
	if wave_data.is_empty():
		print("Wave data Empty")
		return
	
	# fill enemy pool
	var enemies = wave_data["enemies"]
	enemy_pool.clear()
	enemy_pool["ghoul"] = enemies.get("ghoul", 0)
	enemy_pool["cultist"] = enemies.get("cultist", 0)
	enemy_pool["duck"] = enemies.get("duck", 0)
	
	#Assign spawn time and max population
	var spawn_time = wave_data["spawn_time"]
	var max_pop = wave_data["max_population"]

	alive_ghouls_allowed = max_pop
	change_spawn_time(spawn_time)
	print("Wave ", wavemanager.current_wave)
	
	for player in players:
		if player.name != "Player":
			continue
		
		var playerhud = player.get_node("HUD")
		if playerhud.has_method("wave_fade_in"):
			wavebell.play()
			playerhud.wave_fade_in(wavemanager.current_wave)


func pick_random_enemy():
	available_enemy.clear()
	
	for enemy in enemy_pool.keys():
		if enemy_pool[enemy] > 0:
			available_enemy.append(enemy)
	
	if available_enemy.is_empty():
		return ""
	
	var chosen = available_enemy.pick_random()
	enemy_pool[chosen] -= 1   
	return chosen


func spawn_enemy(spawn: Node2D):
	if alive_ghouls >= alive_ghouls_allowed or not Allowed:
		return  # max population reached or not allowed
	
	# pick a random enemy from the pool
	var enemy_name = pick_random_enemy()
	if enemy_name == "":
		return  # no more enemies left in wave
	
	
	# instantiate the proper scene
	var new_mob: Node2D
	match enemy_name:
		"duck":
			new_mob = DuckScene.instantiate()
			print("Spawned Duck")
		"cultist":
			new_mob = PreacherScene.instantiate()
			print("Spawned Cultist")
		"ghoul":
			new_mob = AswangScene.instantiate()
			print("Spawned Ghoul")
		_:
			print("Spawned unknown")
			return  # unknown enemy, just skip
	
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


#change spawn time randomly at a certain value for every spawn involve
func change_spawn_time(base_time: float):
	if base_time > 0.0:
		var diff := 1.3
		
		spawn1timer.wait_time  = randf_range(base_time - diff, base_time + diff)
		spawn2timer.wait_time  = randf_range(base_time - diff, base_time + diff)
		spawn3timer.wait_time  = randf_range(base_time - diff, base_time + diff)
		spawn4timer.wait_time  = randf_range(base_time - diff, base_time + diff)
		spawn5timer.wait_time  = randf_range(base_time - diff, base_time + diff)
		spawn6timer.wait_time  = randf_range(base_time - diff, base_time + diff)
		spawn7timer.wait_time  = randf_range(base_time - diff, base_time + diff)
		spawn8timer.wait_time  = randf_range(base_time - diff, base_time + diff)
		spawn9timer.wait_time  = randf_range(base_time - diff, base_time + diff)
		spawn10timer.wait_time = randf_range(base_time - diff, base_time + diff)
		spawn11timer.wait_time = randf_range(base_time - diff, base_time + diff)
		spawn12timer.wait_time = randf_range(base_time - diff, base_time + diff)
		
		print("Spawn time randomized around: ", base_time)
	else:
		print("Invalid Spawn Time: ", base_time)


func _on_town_area_body_entered(body: Node2D) -> void:
	print("Town Area")
	if body.name == "Player":
		players.append(body)
		wavestarter.start()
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
		print(players)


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

# starts the game player is ready
func _on_wave_timer_timeout() -> void:
	if !isGameStarted:
		isGameStarted = true
		wavestarter.stop()

# checks if all enemy is dead and proceed to load the next wave
func _on_wave_monitor_timeout() -> void:
	var alivecount = count_alive_enemies()
	
	if isGameStarted:
		if available_enemy.is_empty() and alivecount == 0:
			loadwave()
			print("next wave")
		else:
			print("wave not done")
			print("Enemies: ", available_enemy)
			print("alive enemy: ", alivecount)

# Count Alive Enemies
func count_alive_enemies() -> int:
	var enemycounter = 0
	
	for area in mobcounter.get_overlapping_areas():
		if area.name == "HurtBox": 
			var enemy = area.get_parent()
			print(enemy.name)
			if enemy.name != "Player":
				if enemy.name != "Player" and enemy.isAlive:
					enemycounter += 1
	
	return enemycounter


func _on_mob_checker_timeout() -> void:
	var alivecount = count_alive_enemies()
	
	for player in players:
		if player.name != "Player":
			continue
		
		var playerhud = player.get_node("HUD")
		if playerhud.has_method("countmob"):
			playerhud.countmob(alivecount)
