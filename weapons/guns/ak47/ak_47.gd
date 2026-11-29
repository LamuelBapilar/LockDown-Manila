extends Sprite2D

@onready var Bullet_Pool = $"../../../BulletPool"
@onready var Casing_Pool = $"../../../CasingPool"

@onready var user_camera = $"../../Camera2D"
@onready var user_crossair = $"../../Weapon"
@onready var user_hud = $"../../HUD"
@onready var user = $"../.."
@onready var muzzle = $AnimatedSprite2D
@onready var muzzleflash = $Barrel/PointLight2D
@onready var muzzleflashtimer = $Barrel/PointLight2D/FlashTimer
@onready var firerate = $RPM
@onready var reload = $Reload
@onready var reload_sfx = $ReloadSFX
@onready var no_ammo_sfx = $NoAmmoSFX
@onready var barrel = $Barrel
@onready var ejector = $Ejector
@onready var gunshot = $GunshotSFX


var gun_size: float = 0.51
var can_fire: bool = true
var can_aim: bool = true
var isloaded: bool = true
var recoil_shake: float = 12
var recoil_shake_duration: float = 0.1
var gun_noise: int = 550 # how loud the gun
var mag_size: int = 30 
var mags: int = 10 * mag_size # extra mags for gun
var bullets: int = clamp(30, 0, mag_size) # current ammo in the mag
var spare_bullets: int = clamp(mags , 0, mags) # gun spare bullets
var damage: int = 40
var range_to_meter = 10 # minor adjustment for the pixel to meter in-game
var effective_range = 30 * range_to_meter
var penetration: int = 70
var accuracy: float = 1  # default accuracy penalty
var current_recoil: float = accuracy # current accuracy penalty
var max_recoil: float = 20.0 # max accuracy penalty
var running_max_recoil: float = 30.0 # max accuracy penalty while running
var recoil_increment: float = 4 # additional accuracy penalty per shot
var running_recoil_increment: float = 5 # additional accuracy penalty per shot while running
var recoil_decrement: float = 0.05 # accuracy recovery rate per frame(delta)
var aim_range = 1.3


func _ready() -> void:
	randomize()
	muzzleflash.energy = 0
	muzzle.play("idle")


func _process(_delta: float) -> void:
	
	look_at(get_global_mouse_position()) # point weapon where the mouse cursor is 
	
	
	if user.has_method("aim") and can_aim:
		if Input.is_action_pressed("ui_aim"):
			recoil_increment = 3
			recoil_shake = 8
			user.aim(aim_range)
			user.canRun = false
		else:
			recoil_increment = 4
			recoil_shake = 12 
			user.aim(1.5)
			user.canRun = true
	
	#handle crosshair display
	if user_crossair.has_method("handle_recoil") and current_recoil > accuracy:
		user_crossair.handle_recoil(current_recoil, accuracy, effective_range)
	# handle ammo Label 
	if user_hud.has_method("handle_bullets"):
		user_hud.handle_bullets(bullets, spare_bullets, "", "AK_bullet_png")
	 
	rotation_degrees = wrap(rotation_degrees, 0, 360) # reads ang limits the degrees to 0 - 360 degress (prevents getting above degrees when you keep spinning)
	
	if rotation_degrees > 90 and rotation_degrees < 270: # flip the gun properly vertical it works like magic not gonna lie
		scale.y = gun_size * -1
		scale.x = gun_size
	else:
		scale.y = gun_size
		scale.x = gun_size
	
	if bullets == 0:
		isloaded = false
	
	if Input.is_action_just_pressed("ui_reload") and not Input.is_action_pressed("ui_fire"):
		reload_gun()
	
	if Input.is_action_just_pressed("ui_check_mag") and reload.is_stopped():
		mag_status(bullets)
	
	gunfire()


func gunfire() -> void:
	# weapon recoil protoype
	#var passive_offset = 20
	#var active_offset = -20
	#var offset_decrement = 0.001
	#var current_offset = clamp(20, active_offset, passive_offset)
	
	if Input.is_action_just_pressed("ui_fire") and !isloaded:
		no_ammo_sfx.play()
		user.gunshot_generator(100)
	
	if Input.is_action_pressed("ui_fire") and can_fire and isloaded:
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
		
		if Input.is_action_pressed("ui_sprint"):
			current_recoil = clamp(current_recoil + running_recoil_increment, accuracy, running_max_recoil)
		else:
			current_recoil = clamp(current_recoil + recoil_increment, accuracy, max_recoil)
		
		bullet_instance.activate(barrel.global_position, rotation + recoil_radians, damage, penetration, effective_range, user)
	
		# Random gunshot pitch
		var pitch = randf_range(1, 1.2)
		gunshot.pitch_scale = pitch
		reload_sfx.pitch_scale = pitch
		gunshot.play()
	
		bullets -= 1
		muzzle.play("muzzle")
		muzzleflash.energy = 2.0
		muzzleflashtimer.start()
		can_fire = false
		firerate.start()
		user.gunshot_generator(gun_noise)
		user_camera.camera_shake(recoil_shake, recoil_shake_duration)
		# weapon recoil protoype
		#current_offset = active_offset
		#offset.x -= 5
	else:
		# Decrease recoil gradually
		current_recoil = lerp(current_recoil, accuracy, recoil_decrement)
		# weapon recoil protoype
		#current_offset = lerpf(current_offset, passive_offset, offset_decrement)
		#offset.x = current_offset
		
		# Prevent negative or stuck recoil
		if current_recoil < accuracy:
			current_recoil = accuracy

func reload_gun ():
	if bullets < mag_size and reload.is_stopped():
		if spare_bullets == 0:
			if user.has_method("talk_generator"):
				user.talk_generator("No More Ammo...")
		else:
			if user.has_method("talk_generator"):
				user.talk_generator("Reloading...")
				can_fire = false
				can_aim = false 
				user.isReloading = true
				reload.start()
				reload_sfx.play()
	else:
		return


func _on_reload_timeout() -> void:
	var needed_bullets = mag_size - bullets
	
	if spare_bullets < needed_bullets:
		bullets += spare_bullets
		spare_bullets -= spare_bullets
	else:
		bullets += needed_bullets
		spare_bullets -= needed_bullets
	
	isloaded = true
	can_fire = true
	can_aim = true
	user.isReloading = false
	reload.stop()




func _on_rpm_timeout() -> void:
	muzzle.play("idle")
	can_fire = true
	firerate.stop()
	

func _on_flash_timer_timeout() -> void:
	muzzleflash.energy = 0


func mag_status(ammo):
	var ammo_percentage = (float(ammo) / float(mag_size)) * 100
	var ammo_status
	
	if ammo_percentage == 100:
		ammo_status = "Full Magazine"
	elif ammo_percentage > 70:
		ammo_status = "More Than Half"
	elif ammo_percentage > 50:
		ammo_status = "Half"
	elif ammo_percentage > 30:
		ammo_status = "Less Than Half"
	elif ammo_percentage < 30 and ammo_percentage != 0:
		ammo_status = "Almost Empty"
	elif ammo_percentage == 0:
		ammo_status = "Empty Magazine"
	else:
		ammo_status = "Unknown"
	
	if user.has_method("talk_generator"):
		user.talk_generator(ammo_status)
		reload_sfx.play()
	else:
		print("invalid")
