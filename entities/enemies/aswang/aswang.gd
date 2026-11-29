extends CharacterBody2D

@onready var Player = get_node("../Player")
@onready var animation = $Animation
@onready var animation_aswang_shader = animation.material
@onready var detection = $PlayerDetect/CollisionShape2D
@onready var detection_radius = $PlayerDetect/Visual
@onready var hurtbox = $HurtBox
@onready var hitbox = $HitBox
@onready var attacktimer = $HitBox/AttackTimer
@onready var vision = $LineOfSight
@onready var sighttimer = $SightTimer
@onready var idletimer = $IdleTimer
@onready var idletimeout = $IdleTimeout
@onready var despawntimer = $DespawnTimer
@onready var pathfind: NavigationAgent2D = $Pathfinding
@onready var walk_sfx = $WalkSFX
@onready var hit_sfx = $HitSFX
@onready var debug_indicator = $debug
@onready var debug_indicator_timer = $debug/Timer
@onready var bloodsplatter = preload("res://effects/blood/blood_splatter.tscn")

@export var health: float = 100.0
@export var speed: float = 140
@export var damage: float = 10
@export var attack_distance: float = 25.0
@export var ismoving = false

var isAlive: bool = true
var isDetected: bool = false
var lastPlayerPosition: Vector2 = Vector2.ZERO
var idlepoint: Vector2 = Vector2.ZERO
var isWandering: bool = false
var isSpotted: bool = false
var goingToLastSpot: bool = false
var isAttacking: bool = false
var canAttack = true
var target = null
var damage_taken: int = 0

# cooldown timer for path updates
var path_update_interval = 0.2 * randf_range(1.0, 1.5) # seconds
var path_update_timer = 0.0

func _ready():
	randomize()
	animation_aswang_shader = animation.material.duplicate()
	animation.material = animation_aswang_shader
	set_process(false)
	
	vision.scale.x = 1
	animation.play("idle")
	pathfind.velocity_computed.connect(_on_pathfinding_velocity_computed)

func _process(_delta: float):
	if !isAlive:
		animation.play("dead")

func _physics_process(delta):
	if isAlive:
		var detect_radius = detection.shape.radius
		detection_radius.show_radius(detect_radius)
		ismoving = false
		path_update_timer -= delta  # cooldown timer
		
		# Movement Logic
		if isDetected or isSpotted:
			var distance_to_player = global_position.distance_to(Player.global_position)
			if  target != null:
				distance_to_player = global_position.distance_to(target.global_position)
	
			if distance_to_player <= attack_distance and target != null:
				velocity = Vector2.ZERO
				isAttacking = true
				if canAttack and attacktimer.is_stopped():
					if target.has_method("take_damage"):
						target.take_damage(damage) 
						canAttack = false
						animation.play("attack")
						attacktimer.start()
			else:
				isAttacking = false
				animation.play("run")
	
				if path_update_timer <= 0.0:
					pathfind.target_position = Player.global_position
					lastPlayerPosition = Player.global_position
					path_update_timer = path_update_interval
	
				isWandering = false
				ismoving = true
	
		elif goingToLastSpot:
			var toLast = lastPlayerPosition - global_position
			if toLast.length() > 5:
				animation.play("run")
	
				if path_update_timer <= 0.0:
					pathfind.target_position = lastPlayerPosition
					path_update_timer = path_update_interval
	
				ismoving = true
			else:
				goingToLastSpot = false
				animation.play("idle")
				isWandering = false
	
		elif isWandering:
			var toTarget = idlepoint - global_position
			if toTarget.length() > 5:
				if path_update_timer <= 0.0:
					pathfind.target_position = idlepoint
					path_update_timer = path_update_interval
	
				ismoving = true
			else:
				isWandering = false
				animation.play("idle")
	
		else:
			velocity = Vector2.ZERO
			animation.play("idle")
			ismoving = false
	
		# Movement path
		if not pathfind.is_navigation_finished() and !isAttacking:
			var next_pos = pathfind.get_next_path_position()
			var direction = (next_pos - global_position).normalized()
			pathfind.set_velocity(direction * speed)
	
		move_and_slide()
	
		# Flip visual
		if velocity.x > 0:
			animation.flip_h = false
			vision.scale.x = 1
		elif velocity.x < 0:
			animation.flip_h = true
			vision.scale.x = -1
	
		# Idle patrol
		if not isDetected and not isSpotted and not goingToLastSpot and not isWandering:
			if idletimer.is_stopped():
				idletimer.start()
		else:
			idletimer.stop()
	
		# Walk sound
		if ismoving:
			if not walk_sfx.playing:
				walk_sfx.play()
		else:
			walk_sfx.stop()
	else:
		animation.play("dead")

func _on_pathfinding_velocity_computed(safe_velocity: Vector2) -> void:
	velocity = safe_velocity

func _on_player_detect_body_entered(body: Node2D):
	if body.name == "Player":
		isDetected = true

func _on_player_detect_area_entered(area: Area2D):
	if area.name == "Noise" or area.name == "Gunshot":
		isDetected = true

func _on_player_detect_area_exited(area: Area2D):
	if area.name == "Noise" or area.name == "Gunshot":
		isDetected = false
		goingToLastSpot = true

func _on_line_of_sight_body_entered(body: Node2D) -> void:
	if body.name == "Player":
		sighttimer.start()

func _on_line_of_sight_body_exited(body: Node2D) -> void:
	if body.name == "Player":
		sighttimer.stop()
		goingToLastSpot = true

func verify_Sighting(from: Vector2, to: Vector2) -> bool:
	var space_state = get_world_2d().direct_space_state
	var polygon_shape = $LineOfSight/CollisionPolygon2D.polygon
	var max_range := 0.0

	for point in polygon_shape:
		var distance = point.length()
		if distance > max_range:
			max_range = distance

	if from.distance_to(to) > max_range:
		return false

	var query = PhysicsRayQueryParameters2D.create(from, to)
	query.collision_mask = 1
	query.exclude = [self]

	var result = space_state.intersect_ray(query)

	if result.is_empty():
		return true
	elif result.collider.name == "Player":
		return true
	else:
		return false

func idle_point():
	var detect_radius = detection.shape.radius
	var angle = randf() * TAU
	var distance = randf() * detect_radius
	var offset = Vector2(cos(angle), sin(angle)) * distance
	return $PlayerDetect.global_position + offset

func _on_idle_timer_timeout():
	idletimeout.start()
	idlepoint = idle_point()
	isWandering = true
	animation.play("run")

func _on_idle_timeout_timeout() -> void:
	idletimer.start()
	isWandering = false
	animation.play("idle")

func _on_sight_timer_timeout() -> void:
	if Player:
		var has_sight = verify_Sighting(global_position, Player.global_position)
		isSpotted = has_sight

func _on_walking_sfx_finished() -> void:
	var pitch = 1.0
	if ismoving:
		pitch = randf_range(0.9, 1.1)
		walk_sfx.pitch_scale = pitch
		walk_sfx.play()
	else:
		walk_sfx.stop()

func take_damage(damage_received):
	health -= damage_received

	if isAlive:
		var blood = bloodsplatter.instantiate()
		blood.global_position = global_position
		blood.rotation = rotation
		get_tree().current_scene.add_child(blood)
		flash_white()

		var pitch = randf_range(2, 2.5)
		hit_sfx.pitch_scale = pitch
		hit_sfx.play()

	if health <= 0:
		isAlive = false
		walk_sfx.stop()
		hurtbox.collision_layer = 0
		self.collision_layer = 0
		self.collision_mask = 0
		pathfind.avoidance_layers = 0
		pathfind.avoidance_mask = 0
		self.z_index = 1
		set_process(true)
		set_physics_process(false)
		animation.play("dead")
		despawntimer.start()

func _on_despawn_timer_timeout() -> void:
	queue_free()

func flash_white():
	animation_aswang_shader.set_shader_parameter("flash_strength", 1.0)
	await get_tree().create_timer(0.05).timeout
	animation_aswang_shader.set_shader_parameter("flash_strength", 0.0)

func damage_dealt(hit_damage):
	debug_indicator.clear()
	debug_indicator.add_text(hit_damage)
	debug_indicator_timer.start()


func _on_timer_timeout() -> void:
	debug_indicator.clear()


func _on_hit_box_area_entered(detected_hurtbox: Area2D) -> void:
	if detected_hurtbox.name == "HurtBox" and isAlive and canAttack:
		target = detected_hurtbox.get_parent()


func _on_hit_box_area_exited(detected_hurtbox: Area2D) -> void:
	if detected_hurtbox.name == "HurtBox":
		var current_target = detected_hurtbox.get_parent()
		if current_target == target:
			target = null

func _on_attack_timer_timeout() -> void:
	canAttack = true
	attacktimer.stop()
