extends CanvasLayer

@onready var damagetimer = $Control/HealthBar/DamageBar/DamageTimer
@onready var damagebar = $Control/HealthBar/DamageBar
@onready var healthbar = $Control/HealthBar
@onready var traumabar = $Control/HealthBar/TraumaBar
@onready var staminabar = $Control/HealthBar/StaminaBar

@onready var ammolabel = $Control/Ammo

var current_HP = 100.0
var current_stamina = 100.0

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

func handle_bullets(current_bullets, spare_bullets, status):
	var current_ammo: String = str(current_bullets) + " / " + str(spare_bullets) + " " + str(status)
	ammolabel.text = current_ammo
