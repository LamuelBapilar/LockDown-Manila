extends CanvasLayer

@onready var blackscreen = $Control/BlackScreen
@onready var loadingscreen = $Control/BlackScreen/CanvasLayer/Loading
@onready var damagetimer = $Control/HealthBar/DamageBar/DamageTimer
@onready var damagebar = $Control/HealthBar/DamageBar
@onready var healthbar = $Control/HealthBar
@onready var traumabar = $Control/HealthBar/TraumaBar
@onready var staminabar = $Control/HealthBar/StaminaBar

@onready var ammolabel = $Control/Ammo
@onready var ammocounter = $Control/Ammo/AmmoCounter
@onready var effectcounter = $Control/EffectCounter

@onready var mobcounter = $Control/Enemies

var debuffhudscene := preload("res://entities/player/hud/status_icons/debuff_buff_hud.tscn")
var bullethhudScene := preload("res://entities/player/hud/bullet_hud/Bullet_Hud.tscn")
var bullet_png := preload("res://entities/player/hud/bullet_hud/assets/bullet_display.png") 
var ak_bullet_png := preload("res://entities/player/hud/bullet_hud/assets/AK_bullet_display.png")
var m4_bullet_png := preload("res://entities/player/hud/bullet_hud/assets/M4_bullet_display.png")
var shell_png := preload("res://entities/player/hud/bullet_hud/assets/Shell_display.png")
var grenade_png := preload("res://weapons/throwables/grenade/Grenade_Safe_Display.png")
var molotov_png := preload("res://weapons/throwables/molotov/Molotov.png")
var flash_png := preload("res://weapons/throwables/flashbang/Flash_Safe.png")

var current_HP = 100.0
var current_stamina = 100.0
var current_bullet_hud_texture = bullet_png

func _ready() -> void:
	mobcounter.visible = false  # debug for knowing how many zombies in arena 
	blackscreen.visible = true
	blackscreen.modulate.a = 2
	screen_fade_in()
	spawn_bullets_hud(200)


func damage_HP(health):
	current_HP = health
	healthbar.value = health
	traumabar.value = health
	damagetimer.start()

func _on_damage_timer_timeout() -> void:
	damagebar.value = current_HP

func handle_stamina_health(stamina, health):
	current_stamina = stamina
	current_HP = health
	staminabar.value = stamina
	healthbar.value = health

func handle_bullets(current_bullets, spare_bullets, status, texture):
	var current_ammo: String = str(current_bullets) + " / " + str(spare_bullets) + " " + str(status)
	ammolabel.text = current_ammo
	update_bullet_hud(current_bullets)
	update_bullet_hud_texture(texture)

func spawn_debuff_hud(value):
	# check existing debuffs
	for child in effectcounter.get_children():
		print("matched")
		if child.value == value:
			var timer = child.get_node_or_null("Timer")
			if timer:
				match value:
					"fracture":
						timer.wait_time = 20.0
					"bleed":
						timer.wait_time = 5.0
					_:
						timer.wait_time = 6.0
				timer.start()
			return  

	# spawn new debuff
	var debuff = debuffhudscene.instantiate()
	debuff.value = value
	effectcounter.add_child(debuff)

	var debuff_type = debuff.get_node("AnimatedSprite2D")
	var debuff_duration = debuff.get_node("Timer")

	match value:
		"fracture":
			debuff_duration.wait_time = 7.0
			debuff_type.play("fracture")
		"bleed":
			debuff_duration.wait_time = 5.0
			debuff_type.play("bleed")
		"poisoned":
			debuff_duration.wait_time = 10.0
			debuff_type.play("poison")
		_:
			debuff_duration.wait_time = 6.0
			debuff_type.play("fracture")

	debuff_duration.start()




func spawn_bullets_hud(amount: int):
	for i in range(amount):
		var bullet = bullethhudScene.instantiate()
		bullet.visible = false
		ammocounter.add_child(bullet)


func update_bullet_hud(amount: int):
	for i in range(ammocounter.get_child_count()):
		var bullet = ammocounter.get_child(i)
		if bullet.visible != (i < amount):
			bullet.visible = i < amount


func update_bullet_hud_texture(texture):
	var chosen_texture
	
	match texture:
		"bullet_png":
			chosen_texture = bullet_png
		"shell_png":
			chosen_texture = shell_png
		"AK_bullet_png":
			chosen_texture = ak_bullet_png
		"M4_bullet_png":
			chosen_texture = m4_bullet_png
		"Grenade_png":
			chosen_texture = grenade_png
		"Molotov_png":
			chosen_texture = molotov_png
		"Flash_png":
			chosen_texture = flash_png
	
	if current_bullet_hud_texture != chosen_texture:
		for i in range(ammocounter.get_child_count()):
			var bullet = ammocounter.get_child(i)
			var sprite = bullet.get_node("Sprite2D") 
			sprite.texture = chosen_texture
		current_bullet_hud_texture = chosen_texture
	else:
		return
	


func screen_fade_in():
	var blackscreentween = create_tween()
	var loadingcreentween = create_tween()
	loadingcreentween.tween_property(loadingscreen, "modulate:a", 0, 1) 
	blackscreentween.tween_property(blackscreen, "modulate:a", 0, 3) 
	blackscreentween.finished.connect(func():
		blackscreen.visible = false
		loadingscreen.visible = false
	)

func wave_fade_in(wave_num):
	loadingscreen.text = "Wave " + str(wave_num)
	loadingscreen.visible = true
	loadingscreen.modulate.a = 0.0
	
	var tween = create_tween()
	tween.tween_property(loadingscreen, "modulate:a", 1.0, 0.8)
	tween.tween_interval(1.0)
	tween.tween_property(loadingscreen, "modulate:a", 0.0, 0.8)
	
	tween.finished.connect(func():
		loadingscreen.visible = false
	)

func countmob(mob_num):
	mobcounter.text = "Enemies: " + str(mob_num)
