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
var bullethhudScene := preload("res://Bullet_Hud/Bullet_Hud.tscn")
var bullet_png := preload("res://Assets/Weapons/bullet_display.png") 
var ak_bullet_png := preload("res://Assets/Weapons/AK_bullet_display.png")
var m4_bullet_png := preload("res://Assets/Weapons/M4_bullet_display.png")
var shell_png := preload("res://Assets/Weapons/Shell_display.png")

var current_HP = 100.0
var current_stamina = 100.0
var current_bullet_hud_texture = bullet_png

func _ready() -> void:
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
