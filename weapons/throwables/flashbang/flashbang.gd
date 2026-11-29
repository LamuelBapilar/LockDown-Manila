extends Sprite2D

const safetylever = preload("res://weapons/throwables/flashbang/flashbang_lever.tscn")
const flashbang_armed = preload("res://weapons/throwables/flashbang/flashbang_armed.tscn")

const default_sprite = preload("res://weapons/throwables/flashbang/Flash_Safe.png")
const unpinned_sprite = preload("res://weapons/throwables/flashbang/Flash_Unsafe.png")
const armed_sprite = preload("res://weapons/throwables/flashbang/Flash_Armed.png")

@onready var fragmentation = preload("res://weapons/throwables/flashbang/flash_fragmentation.tscn")

@onready var user_instance = $"../.."
@onready var user_hud = $"../../HUD"
@onready var parent = $"."
@onready var flashbang = $Sprite2D
@onready var explosion =  $AnimatedSprite2D
@onready var explosionsfx = $ExplosionSFX
@onready var pullpinsfx = $PullPinSFX
@onready var leverrelease = $LeverReleaseSFX
@onready var throwsfx =  $ThrowSFX
@onready var blastrange = $Range
@onready var blastradius = $BlastRadius
@onready var fusetime =  $FuseTime
@onready var ejector =  $Ejector
@onready var cooldown = $Cooldown

var user = null
@export var explosion_force: float = 1500.0
@export var explosion_radius: float = 200.0
@export var throwable_size: float = 0.2
@export var damage: int = 0
@export var capacity: int = clamp(3, 0, 3)
@export var fragments = 12
@export var degree_increment = 30
@export var range: float = 125  

var is_pin_out = false
var is_lever_out = false
var canThrow = true
var canMonitorFuse = false

var lever_out_dialogs = ["For the Emperor", "Allah Akbhar", "My life for Super Earth", "WITNESS ME!!!"]

func _ready() -> void:
	blastradius.visible = false
	blastrange.energy = 0
	
	flashbang.texture = default_sprite
	flashbang.scale.y = throwable_size
	flashbang.scale.x = throwable_size


func _process(delta: float) -> void:
	controls()
	monitor_fuse_timer()
	handlethrowablehud()


func controls():
	look_at(get_global_mouse_position()) # point weapon where the mouse cursor is 
	rotation_degrees = wrap(rotation_degrees, 0, 360) # reads ang limits the degrees to 0 - 360 degress (prevents getting above degrees when you keep spinning)
	explosion.rotation_degrees = 0
	
	if rotation_degrees > 90 and rotation_degrees < 270: # flip the gun properly vertical it works like magic not gonna lie
		flashbang.scale.y = throwable_size * -1
		flashbang.scale.x = throwable_size
	else:
		flashbang.scale.y = throwable_size
		flashbang.scale.x = throwable_size
	
	if Input.is_action_just_pressed("ui_fire") and !check_throwable_status():
		return
	
	if capacity > 0 and canThrow:
		if Input.is_action_just_pressed("ui_fire") and !is_pin_out:
			pull_pin()
		if Input.is_action_pressed("ui_cycle") and is_pin_out:
			release_safety_lever()
		if Input.is_action_just_released("ui_fire") and is_pin_out:
			throw()


func quickthrow():
	var lever_instance = safetylever.instantiate()
	var flashbang_instance = flashbang_armed.instantiate()
	
	if !check_throwable_status():
		return
	
	if capacity > 0 and canThrow:
		is_pin_out = false
		is_lever_out = false
		canMonitorFuse = false
		fusetime.stop()
		
		capacity -= 1
		canThrow = false
		# safety lever
		lever_instance.global_position = ejector.global_position
		get_tree().root.add_child(lever_instance)
		# flashbang
		flashbang_instance.global_position = ejector.global_position
		get_tree().root.add_child(flashbang_instance)
		
		#sfx
		throwsfx.play()
		pullpinsfx.play()
		leverrelease.play()
		
		cooldown.start()
	
	if user_instance.has_method("talk_generator"):
		user_instance.talk_generator("FLASH OUT!!!")


func throw():
	is_pin_out = false
	
	var lever_instance = safetylever.instantiate()
	var flashbang_instance = flashbang_armed.instantiate()
	var flashbang_script = flashbang_instance.get_node("RigidBody2D/Sprite2D")
	var remaining_time = fusetime.time_left
	
	if !is_lever_out:
		capacity -= 1
		leverrelease.play()
		lever_instance.global_position = ejector.global_position
		get_tree().root.add_child(lever_instance)
		# flashbang
		flashbang_instance.global_position = ejector.global_position
		get_tree().root.add_child(flashbang_instance)
		
	else:
		capacity -= 1
		flashbang_instance.global_position = ejector.global_position
		flashbang_script.currentfuse = remaining_time
		get_tree().root.add_child(flashbang_instance)
		fusetime.stop()
		
	
	is_lever_out = false
	canMonitorFuse = false
	throwsfx.play()
	canThrow = false
	flashbang.visible = false
	cooldown.start()
	if user_hud != null and user_instance.has_method("talk_generator"):
		user_instance.talk_generator("FLASH OUT!!!")


func pull_pin():
	flashbang.texture = unpinned_sprite
	pullpinsfx.play()
	is_pin_out = true
	# put sfx for pulling pin here


func release_safety_lever():
	if !is_lever_out:
		flashbang.texture = armed_sprite
		leverrelease.play()
		fusetime.start()
		is_lever_out = true
		
		var lever_instance = safetylever.instantiate()
		get_tree().root.add_child(lever_instance)
		lever_instance.global_position = ejector.global_position
		
		var dialog = lever_out_dialogs.pick_random()
		if user_hud != null and user_instance.has_method("talk_generator"):
			user_instance.talk_generator(dialog)
		
		await get_tree().create_timer(1.0).timeout
		canMonitorFuse = true


# Attacking Enemy Function
func attack_target():
	blastrange.energy = 1
	explosion.play("default")
	explosionsfx.play()
	flashbang.visible = false
	
	var direction_degree = 0
	
	for fragment in range(fragments):
		var fragmentation_instance = fragmentation.instantiate()
		get_tree().current_scene.add_child(fragmentation_instance)
		fragmentation_instance.activate(global_position, direction_degree, range)
		direction_degree += degree_increment
		
	
	for area in blastradius.get_overlapping_areas():
		if area.name == "PhysicsArea": 
			var parent_body = area.get_parent()
			var dir = (parent_body.global_position - global_position).normalized()
			var dist = global_position.distance_to(parent_body.global_position)
			var force = explosion_force * (1.0 - clamp(dist / explosion_radius, 0.0, 1.0))
			parent_body.apply_impulse(dir * force)
	
	await explosion.animation_finished 
	blastrange.energy = 0
	await explosionsfx.finished
	capacity -= 1
	canThrow = false
	is_lever_out = false
	is_pin_out = false
	canMonitorFuse = false
	cooldown.start()


func _on_fuse_time_timeout() -> void:
	attack_target()


func _on_cooldown_timeout() -> void:
	flashbang.texture = default_sprite
	canThrow = true
	is_lever_out = false
	is_pin_out = false
	flashbang.visible = true
	canMonitorFuse = false
	cooldown.stop()


func check_throwable_status():
	if !canThrow:
		if user_hud != null and user_instance.has_method("talk_generator"):
			user_instance.talk_generator("Throwables cooldown")
			return false
	
	if capacity <= 0:
		if user_hud != null and user_instance.has_method("talk_generator"):
			user_instance.talk_generator("No Throwables Left")
			return false
	
	return true


func monitor_fuse_timer():
	if is_lever_out and canMonitorFuse:
		var remaining_time = snapped(fusetime.time_left, 0.01)
		if user_hud != null and user_instance.has_method("talk_generator"):
			user_instance.talk_generator(str(remaining_time))


func handlethrowablehud():
	if capacity <= 0:
		flashbang.visible = false
	
	if user_hud != null and user_hud.has_method("handle_bullets"):
		user_hud.handle_bullets(capacity, 0, "", "Flash_png")


func _on_throw_sfx_finished() -> void:
	throwsfx.pitch_scale = randf_range(1.0, 1.5)
