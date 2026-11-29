extends Sprite2D

const molotov_armed = preload("res://weapons/throwables/molotov/molotov_armed.tscn")

const default_sprite = preload("res://weapons/throwables/molotov/Molotov.png")

@onready var fragmentation = preload("res://weapons/throwables/grenade/fragmentation.tscn")

@onready var user_instance = $"../.."
@onready var user_hud = $"../../HUD"
@onready var parent = $"."
@onready var molotov = $Sprite2D
@onready var fireparticlefx = $Sprite2D/CPUParticles2D
@onready var explosion =  $AnimatedSprite2D
@onready var ignitesfx = $IgniteSFX
@onready var fireidlesfx = $FireIdleSFX
@onready var throwsfx =  $ThrowSFX
@onready var ejector =  $Ejector
@onready var cooldown = $Cooldown

var user = null
@export var explosion_force: float = 1500.0
@export var explosion_radius: float = 200.0
@export var throwable_size: float = 0.25
@export var fireparticlefx_size: float = 2
@export var capacity: int = clamp(3, 0, 3)

var islighted = false
var canThrow = true


func _ready() -> void:
	molotov.texture = default_sprite
	fireparticlefx.emitting = false
	
	molotov.scale.y = throwable_size
	molotov.scale.x = throwable_size
	fireparticlefx.scale.y = fireparticlefx_size 
	fireparticlefx.scale.x = fireparticlefx_size



func _process(delta: float) -> void:
	controls()
	handlethrowablehud()


func controls():
	look_at(get_global_mouse_position()) # point weapon where the mouse cursor is 
	rotation_degrees = wrap(rotation_degrees, 0, 360) # reads ang limits the degrees to 0 - 360 degress (prevents getting above degrees when you keep spinning)
	explosion.rotation_degrees = 0
	
	if rotation_degrees > 90 and rotation_degrees < 270: # flip the gun properly vertical it works like magic not gonna lie
		molotov.scale.y = throwable_size * -1
		molotov.scale.x = throwable_size
		fireparticlefx.scale.y = fireparticlefx_size * -1
		fireparticlefx.scale.x = fireparticlefx_size
	else:
		molotov.scale.y = throwable_size
		molotov.scale.x = throwable_size
		fireparticlefx.scale.y = fireparticlefx_size 
		fireparticlefx.scale.x = fireparticlefx_size
	
	
	if Input.is_action_pressed("ui_fire") and !check_throwable_status():
		return
	
	if capacity > 0 and canThrow:
		if Input.is_action_just_pressed("ui_fire") and !islighted:
			light_molotov()
		if Input.is_action_just_released("ui_fire") and islighted:
			throw()


func quickthrow():
	var molotov_instance = molotov_armed.instantiate()
	
	if !check_throwable_status():
		check_throwable_status()
		return
	
	if capacity > 0 and canThrow:
		islighted = false
		capacity -= 1
		canThrow = false
		# grenade
		molotov_instance.global_position = ejector.global_position
		get_tree().root.add_child(molotov_instance)
	
	#sfx
	throwsfx.play()
	ignitesfx.play()
	
	cooldown.start()
	
	if user_hud != null and user_instance.has_method("talk_generator"):
		user_instance.talk_generator("BURN!!!")


func throw():
	islighted = false
	var molotov_instance = molotov_armed.instantiate()
	var molotov_script = molotov_instance.get_node("RigidBody2D/Sprite2D")
	
	capacity -= 1
	molotov_instance.global_position = ejector.global_position
	get_tree().root.add_child(molotov_instance)
	
	throwsfx.play()
	fireidlesfx.stop()
	canThrow = false
	molotov.visible = false
	fireparticlefx.restart()
	fireparticlefx.emitting = false
	cooldown.start()
	
	if user_hud != null and user_instance.has_method("talk_generator"):
		user_instance.talk_generator("FIRE OUT!!!")


func light_molotov():
	ignitesfx.play()
	islighted = true
	fireparticlefx.emitting = true
	fireidlesfx.play()


func _on_cooldown_timeout() -> void:
	molotov.texture = default_sprite
	canThrow = true
	islighted = false
	molotov.visible = true
	fireparticlefx.emitting = false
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


func handlethrowablehud():
	if capacity <= 0:
		molotov.visible = false
	
	if user_hud != null and user_hud.has_method("handle_bullets"):
		user_hud.handle_bullets(capacity, 0, "", "Molotov_png")


func _on_throw_sfx_finished() -> void:
	throwsfx.pitch_scale = randf_range(1.0, 1.5)


func _on_fire_idle_sfx_finished() -> void:
	fireidlesfx.play()
