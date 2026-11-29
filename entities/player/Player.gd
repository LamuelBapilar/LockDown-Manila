extends CharacterBody2D

@onready var player = $Animation
@onready var camera = $Camera2D
@onready var noise_radius = $Noise/Visual
@onready var noise_shape = $Noise/Radius.shape
@onready var gunshot_radius = $Gunshot/Visual
@onready var gunshot_shape = $Gunshot/Radius.shape
@onready var gunshot_timer = $Gunshot/GunshotTimer
@onready var talk = $Talk
@onready var talk_timer = $Talk/TalkTimer
@onready var walk_sfx = $WalkingSFX
@onready var hit_sfx = $HitSFX
@onready var buy_sfx = $BuySFX
@onready var heart_sfx = $HeartSFX
@onready var hurtbox = $HurtBox
@onready var bloodsplatter = preload("res://effects/blood/blood_splatter.tscn")
@onready var animation_player_shader = player.material
@onready var hud = $HUD
@onready var fps = $HUD/Control/FPS
@onready var points = $HUD/Control/Points
@onready var hurteffect = $HUD/Control/HurtEffect
#@onready var flashlight = $flashlight

@export var isAlive = true
@export var isMoving = false
@export var health: float = clampf(100.0, 0.0, 100.0)
@export var stamina: float = clampf(100.0, 0.0, 100.0)
@export var health_recovery: float = 0.01
@export var stamina_recovery: float = 0.2
@export var running_stamina_reduction: float = 0.2
@export var walkspeed := 120
@export var runspeed := 200
@export var current_points := 10000
@export var zoom_dripcheck := 5.0
@export var fps_limit := 80
var decibels: int = 0
var gunshot_decibels: int = 0
var isDead = false
var canRun = false
var isReloading = false

# debuff conditions
var fracture = false
var bleed = false
var poison = false
var onfire = false

func _ready():
	randomize()
	player.play("idle")
	#Engine.max_fps = fps_limit
	animation_player_shader = player.material.duplicate()
	player.material = animation_player_shader
	hurteffect.modulate.a = 0
	debuff()

func _physics_process(delta):
	
	fps.text = "FPS:" + str(Engine.get_frames_per_second())
	points.text = str(current_points)
	
	 
	#var direction = get_global_mouse_position() - flashlight.global_position
	#flashlight.rotation = direction.angle()
	debuff()
	controls()
	health_indicator()
	move_and_slide()
	noise_generator(decibels)

func controls():
	var input_vector = Vector2(
		Input.get_action_strength("ui_right") - Input.get_action_strength("ui_left"),
		Input.get_action_strength("ui_down") - Input.get_action_strength("ui_up")
	)
	
	if Input.is_action_pressed("ui_dripcheck") and !Input.is_action_pressed("ui_aim"):
		aim(zoom_dripcheck)
	
	if input_vector.length() > 0:
		input_vector = input_vector.normalized()
	
		if Input.is_action_pressed("ui_sprint") and stamina > 0.0 and canRun:
			velocity = input_vector * runspeed
			stamina -= running_stamina_reduction
			hud.handle_stamina_health(stamina, health)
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


func handle_points(received, operation):
	if operation == "increase":
		current_points += received
	if operation == "decrease":
		if received <= current_points:
			current_points -= received
			buy_sfx.play()
		else:
			print("Not Enough Points")


func health_indicator():
	var effect_visibility = 0.0
	
	if isAlive:
		if health < 20.0 and !bleed:
			effect_visibility = 0.6
			health_recovery = 0.03
			if not heart_sfx.playing:
				heart_sfx.play()
		else:
			effect_visibility = 0.0
			health_recovery = 0.01
			if heart_sfx.playing:
				heart_sfx.stop()
		
		if stamina < 100.0 and !Input.is_action_pressed("ui_sprint") or stamina < 100.0 and !canRun:
			stamina += stamina_recovery
		
		if health < 100.0 and !bleed:
			health += health_recovery
		if bleed and health >= 10.0:
			effect_visibility = 0.4
			health -= 0.02
			hud.damage_HP(health)
		
		hud.handle_stamina_health(stamina, health)
		
		if hurteffect.modulate.a > effect_visibility:
			hurteffect.modulate.a -= 0.05
		if hurteffect.modulate.a < effect_visibility:
			hurteffect.modulate.a += 0.05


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
		
		if Input.is_action_pressed("ui_sprint") and stamina > 0.0 and canRun:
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


func take_damage(damage, points, origin):
	health -= damage
	hud.damage_HP(health)

	if isAlive:
		var blood = bloodsplatter.instantiate()
		blood.global_position = global_position
		blood.rotation = rotation
		get_tree().current_scene.add_child(blood)
		hurt_effect()

		var pitch = randf_range(1, 1.2)
		hit_sfx.pitch_scale = pitch
		hit_sfx.play()

	if health <= 0:
		isAlive = false
		walk_sfx.stop()
		hurtbox.monitorable = false
		health_recovery = 0.0


func hurt_effect():
	animation_player_shader.set_shader_parameter("flash_strength", 1.0)
	hurteffect.modulate.a = 1.0
	await get_tree().create_timer(0.05).timeout
	animation_player_shader.set_shader_parameter("flash_strength", 0.0)


func _on_heart_sfx_finished() -> void:
	var pitch = randf_range(0.9, 1.2)
	heart_sfx.pitch_scale = pitch
	heart_sfx.play()


func aim(aimRange):
	camera.user_range = aimRange

func debuff():
	if fracture or isReloading:
		canRun = false
	else:
		canRun = true
	
	if bleed:
		bleed = true
	else:
		bleed = false
	
	if poison:
		pass
	else:
		pass


func inflict_debuff(debuff: String):
	match debuff:
		"onfire":
			if !onfire:
				onfire = true
				var fire_scene = preload("res://weapons/throwables/molotov/fire_debuff.tscn")
				var fire_instance = fire_scene.instantiate()
				add_child(fire_instance)
				await get_tree().create_timer(12.0).timeout
				onfire = false
		_:
			pass
