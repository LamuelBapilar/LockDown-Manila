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
@onready var load_sfx = $LoadSFX
@onready var reload_sfx = $ReloadSFX
@onready var no_ammo_sfx = $NoAmmoSFX
@onready var barrel = $Barrel
@onready var ejector = $Ejector
@onready var gunshot = $GunshotSFX


var gun_size: float = 0.3
var can_fire: bool = true
var isloaded: bool = true
var recoil_shake: float = 30
var recoil_shake_duration: float = 0.3
var gun_noise: int = 500 # how loud the gun
var mag_size: int = 7 # gun capcaity
var mags: int = 5 * mag_size # extra mags for gun
var bullets: int = clamp(7, 0, mag_size) # current ammo in the mag
var spare_bullets: int = clamp(mags , 0, mags) # current spare bullets
var damage: int = 120 # initial damage
var range_to_meter = 10
var effective_range = 25 * range_to_meter # effective range of the gun in game meters (this will multiplied by 10 for game adjustment)
var penetration: int = 85 # penetration chance for the example is 10 or 10%
var accuracy: float = 1.0  # default accuracy penalty
var current_recoil: float = 0 # current accuracy penalty
var max_recoil: float = 100.0 # max accuracy penalty
var running_max_recoil: float = 100.0 # max accuracy penalty while running
var recoil_increment: float = 50 # additional accuracy penalty per shot
var running_recoil_increment: float = 75 # additional accuracy penalty per shot while running
var recoil_decrement: float = 0.02 # accuracy recovery rate per frame(delta)
var aim_range = 1.42


func _ready() -> void:
	muzzle.play("idle")
	muzzleflash.energy = 0
	randomize()


func _process(_delta: float) -> void:
	
	look_at(get_global_mouse_position()) # point weapon where the mouse cursor is 
	
	if user.has_method("aim"):
		if Input.is_action_pressed("ui_aim"):
			recoil_increment = 25
			recoil_shake = 20
			user.aim(aim_range)
			user.canRun = false
		else:
			recoil_increment = 50
			recoil_shake = 30
			user.aim(1.5)
			user.canRun = true
	
	#handle crosshair display
	if user_crossair.has_method("handle_recoil") and current_recoil > accuracy:
		user_crossair.handle_recoil(current_recoil, accuracy, effective_range)
	# handle ammo display 
	if user_hud.has_method("handle_bullets"):
		user_hud.handle_bullets(bullets, spare_bullets, "", "bullet_png")
	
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
	if Input.is_action_just_pressed("ui_fire") and !isloaded:
		no_ammo_sfx.play()
		user.gunshot_generator(100)
	
	if Input.is_action_just_pressed("ui_fire") and can_fire and isloaded:
		# call for a Bullet node
		var bullet_instance = Bullet_Pool.get_bullet()
		
		# Increase recoil per shot (pero cap sa max) and put send bullet penetration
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
	else:
		# Decrease recoil gradually
		current_recoil = lerp(current_recoil, accuracy, recoil_decrement)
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
				reload.start()
				reload_sfx.play()
	else:
		return


func _on_reload_timeout() -> void:
	# call for a Casing node
	var needed_bullets = mag_size - bullets
	
	for i in range(needed_bullets):
		var casing_instance = Casing_Pool.get_casing()
		casing_instance.activate()
		casing_instance.global_position = ejector.global_position
		casing_instance.rotation_degrees = ejector.rotation_degrees
	
	if spare_bullets < needed_bullets:
		bullets += spare_bullets
		spare_bullets -= spare_bullets
	else:
		bullets += needed_bullets
		spare_bullets -= needed_bullets
	
	isloaded = true
	can_fire = true
	reload.stop()
	

func _on_rpm_timeout() -> void:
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
