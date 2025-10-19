extends CharacterBody2D

@onready var player = $Animation
@onready var noise_radius = $Noise/Visual
@onready var noise_shape = $Noise/Radius.shape
@onready var gunshot_radius = $Gunshot/Visual
@onready var gunshot_shape = $Gunshot/Radius.shape
@onready var gunshot_timer = $Gunshot/GunshotTimer
@onready var talk = $Talk
@onready var talk_timer = $Talk/TalkTimer
@onready var walk_sfx = $WalkingSFX
@onready var hit_sfx = $HitSFX
@onready var hurtbox = $HurtBox
@onready var bloodsplatter = preload("res://Blood/blood_splatter.tscn")
@onready var animation_player_shader = player.material
@onready var hud = $HUD
@onready var fps = $HUD/Control/FPS
#@onready var flashlight = $flashlight

@export var isAlive = true
@export var isMoving = false
@export var health: float = clampf(100.0, 0.0, 100.0)
@export var stamina: float = clampf(100.0, 0.0, 100.0)
@export var stamina_recovery: float = 0.2
@export var running_stamina_reduction: float = 0.35
@export var walkspeed := 120
@export var runspeed := 200
@export var fps_limit := 80
var decibels: int = 0
var gunshot_decibels: int = 0


func _ready():
	randomize()
	player.play("idle")
	Engine.max_fps = fps_limit
	animation_player_shader = player.material.duplicate()
	player.material = animation_player_shader

func _physics_process(_delta):
	
	fps.text = "FPS:" + str(Engine.get_frames_per_second())
	
	var input_vector = Vector2(
		Input.get_action_strength("ui_right") - Input.get_action_strength("ui_left"),
		Input.get_action_strength("ui_down") - Input.get_action_strength("ui_up")
	)
	
	if stamina < 100.0 and !Input.is_action_pressed("ui_sprint"):
		stamina += stamina_recovery
		hud.handle_stamina(stamina)
	
	if input_vector.length() > 0:
		input_vector = input_vector.normalized()
	
		if Input.is_action_pressed("ui_sprint") and stamina > 0.0:
			velocity = input_vector * runspeed
			stamina -= running_stamina_reduction
			hud.handle_stamina(stamina)
			player.play("run")
			isMoving = true
			decibels = 150
		else:
			velocity = input_vector * walkspeed
			player.play("walk")
			isMoving = true
			decibels = 50
		
			if !walk_sfx.playing:
				walk_sfx.play()
	else:
		velocity = Vector2.ZERO
		player.play("idle")
		isMoving = false
		decibels = 0
	
	# Flip sprite depending on mouse cursor direction
	if get_global_mouse_position().x < global_position.x:
		player.flip_h = true
		player.z_index = 5
	else:
		player.flip_h = false
		player.z_index = -1
	 
	#var direction = get_global_mouse_position() - flashlight.global_position
	#flashlight.rotation = direction.angle()
	
	move_and_slide()
	noise_generator(decibels)

func noise_generator(sound):
	if sound >= 0:
		noise_shape.radius = sound
		noise_radius.show_radius(sound)  # make sure `show_radius()` exists or is a custom function

func gunshot_generator(gunshot):
	if gunshot_decibels >= 0:
		gunshot_shape.radius = gunshot
		noise_radius.show_radius(gunshot)
		gunshot_timer.start()
		

func _on_gunshot_timer_timeout() -> void:
	gunshot_decibels = 0
	gunshot_shape.radius = 0
	noise_radius.show_radius(0)
	gunshot_timer.stop()

# handles sound pitch to random
func _on_walking_sfx_finished() -> void:
	var pitch = 1.0
	
	if isMoving:
		
		if Input.is_action_pressed("ui_sprint") and stamina > 0.0:
			pitch = randf_range(2, 2.2)
		else:
			pitch = randf_range(0.9, 1.1)
		
		walk_sfx.pitch_scale = pitch
		walk_sfx.play()
		
	else:
		walk_sfx.stop()

func talk_generator(dialog):
	talk.clear()
	talk.add_text(dialog)
	talk_timer.start()


func _on_talk_timer_timeout() -> void:
	talk.clear()


func take_damage(damage):
	health -= damage
	hud.damage_HP(health)

	if isAlive:
		var blood = bloodsplatter.instantiate()
		blood.global_position = global_position
		blood.rotation = rotation
		get_tree().current_scene.add_child(blood)
		flash_white()

		var pitch = randf_range(1, 1.2)
		hit_sfx.pitch_scale = pitch
		hit_sfx.play()

	if health <= 0:
		isAlive = false
		walk_sfx.stop()
		hurtbox.monitorable = false


func flash_white():
	animation_player_shader.set_shader_parameter("flash_strength", 1.0)
	await get_tree().create_timer(0.05).timeout
	animation_player_shader.set_shader_parameter("flash_strength", 0.0)
