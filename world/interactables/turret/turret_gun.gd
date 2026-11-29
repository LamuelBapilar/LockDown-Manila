extends Node2D

@onready var Bullet_Pool = $"../../BulletPool"
@onready var Casing_Pool = $"../../CasingPool"

@onready var muzzle = $AnimatedSprite2D
@onready var muzzleflash = $Barrel/PointLight2D
@onready var muzzleflashtimer = $Barrel/PointLight2D/FlashTimer
@onready var firerate = $RPM
@onready var barrel = $Barrel
@onready var ejector = $Ejector
@onready var gunshot = $GunshotSFX
@onready var rotationsfx = $RotationSFX
@onready var lineofsight = $ShapeCast2D
@onready var label = $"../Label"



var gun_size: float = 1
var can_fire: bool = true
var isloaded: bool = true
var recoil_shake: float = 15
var recoil_shake_duration: float = 0.1
var gun_noise: int = 350 # how loud the gun
var mag_size: int = 300
var mags: int = 10 * mag_size # extra mags for gun
var bullets: int = clamp(0, 0, mag_size) # current ammo in the mag
var spare_bullets: int = clamp(mags , 0, mags) # gun spare bullets
var damage: int = 25
var range_to_meter = 10 # minor adjustment for the pixel to meter in-game
var effective_range = 30 * range_to_meter
var penetration: int = 50
var accuracy: float = 10.0  # default accuracy penalty
var current_recoil: float = accuracy # current accuracy penalty
var max_recoil: float = 25.0 # max accuracy penalty
var running_max_recoil: float = 16.0 # max accuracy penalty while running
var recoil_increment: float = 1.5 # additional accuracy penalty per shot
var running_recoil_increment: float = 2.5 # additional accuracy penalty per shot while running
var recoil_decrement: float = 0.01 # accuracy recovery rate per frame(delta)
var turret_rotation_speed := 7.0
var turret_rotation_threshold := 0.01

var targets_array = []
var target = null
var clearshot = false
var price: int = 1000
var isActive: bool = false
var buyer: CharacterBody2D = null
var last_buyer: CharacterBody2D = null

func _ready() -> void:
	randomize()
	muzzleflash.energy = 0
	muzzle.play("idle")
	label.text = ""

func _process(_delta: float) -> void:
	target = get_nearest_target()
	has_clear_shot()
	buy()
	
	rotation_degrees = wrap(rotation_degrees, 0, 360) # reads ang limits the degrees to 0 - 360 degress (prevents getting above degrees when you keep spinning)
	
	if rotation_degrees > 90 and rotation_degrees < 270: # flip the gun properly vertical it works like magic not gonna lie
		scale.y = gun_size * -1
		scale.x = gun_size
	else:
		scale.y = gun_size
		scale.x = gun_size
	
	if bullets == 0:
		isloaded = false
	
	aim()
	gunfire()


func gunfire() -> void:
	
	if isActive and isloaded:
			label.text = str(bullets)
	
	if target != null and can_fire and isloaded and clearshot:
		# call for a Bullet node
		var bullet_instance = Bullet_Pool.get_bullet()
		
		# call for a Casing node
		var casing_instance = Casing_Pool.get_casing()
		casing_instance.activate()
		casing_instance.global_position = ejector.global_position
		casing_instance.rotation_degrees = ejector.rotation_degrees
		
		# Increase recoil per shot (pero cap sa max)
		var recoil_degrees = randf_range(-current_recoil, current_recoil)
		var recoil_radians = deg_to_rad(recoil_degrees)
		
		bullet_instance.activate(barrel.global_position, rotation + recoil_radians, damage, penetration, effective_range, last_buyer)
	
		# Random gunshot pitch
		var pitch = randf_range(1, 1.5)
		gunshot.pitch_scale = pitch
		gunshot.play()
	
		bullets -= 1
		muzzle.play("muzzle")
		muzzleflash.energy = 2.0
		muzzleflashtimer.start()
		can_fire = false
		firerate.start()
	else:
		# Decrease recoil gradually
		current_recoil = lerp(current_recoil, accuracy, recoil_decrement)
		# Prevent negative or stuck recoil
		if current_recoil < accuracy:
			current_recoil = accuracy


func aim():
	if target != null and is_instance_valid(target) and isloaded and not target.isDead:
		var target_dir = (target.global_position - global_position).angle() 
		
		var prev_rotation = rotation
		rotation = lerp_angle(rotation, target_dir, turret_rotation_speed * get_process_delta_time())
		
		var is_rotating = abs(angle_difference(prev_rotation, rotation)) > turret_rotation_threshold
		
		if is_rotating:
			if not rotationsfx.playing:
				rotationsfx.play()
		else:
			if rotationsfx.playing:
				rotationsfx.stop()
		
		if target.isDead == true:
			target = null
			if rotationsfx.playing:
				rotationsfx.stop()
	
	else: 
		target = null
		if rotationsfx.playing:
			rotationsfx.stop()

func has_clear_shot():
	
	if lineofsight.is_colliding():
		var collider = lineofsight.get_collider(0)
		
		if collider == target:
			clearshot = true
		else:
			clearshot = false



func get_nearest_target():
	var nearest_target = null
	var target_distance := INF
	   
	for i in targets_array:
		if i == null or not is_instance_valid(i):
			continue
		if i.isDead:
			continue 
					
		var distance = global_position.distance_to(i.global_position)
		if distance < target_distance:
			target_distance = distance
			nearest_target = i
	
	return nearest_target


func _on_rpm_timeout() -> void:
	muzzle.play("idle")
	can_fire = true
	firerate.stop()
	

func _on_flash_timer_timeout() -> void:
	muzzleflash.energy = 0


func buy ():
	if isActive:
		if Input.is_action_just_pressed("ui_interact"):
			if buyer != null and buyer.has_method("handle_points"):
				if buyer.current_points >= price:
					buyer.handle_points(price, "decrease")
					bullets = 300
					label.text = str(bullets)
					isloaded = true
					last_buyer = buyer
				else:
					return


func _on_range_body_entered(body: Node2D) -> void:
	if body.name != "Player":
		targets_array.append(body)

func _on_range_body_exited(body: Node2D) -> void:
		targets_array.erase(body)


func _on_area_2d_body_entered(body: Node2D) -> void:
	if body.name == "Player":
		label.visible = true
		isActive = true
		buyer = body
		
		if buyer.current_points < price and !isloaded:
			label.text = "Need " + str(price) + " to Activate"
		elif isloaded:
			label.text = str(bullets)
		else:
			label.text = "[E] " + str(price) + " to Activate"


func _on_area_2d_body_exited(body: Node2D) -> void:
	if body.name == "Player":
		label.visible = false
		isActive = false
		buyer = null
