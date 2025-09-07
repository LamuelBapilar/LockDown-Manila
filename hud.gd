extends CanvasLayer

@onready var damagetimer = $Control/HealthBar/DamageBar/DamageTimer
@onready var damagebar = $Control/HealthBar/DamageBar
@onready var healthbar = $Control/HealthBar
@onready var traumabar = $Control/HealthBar/TraumaBar
@onready var staminabar = $Control/HealthBar/StaminaBar

var current_HP = 100.0
var current_stamina = 100.0

func damage_HP(health):
	current_HP = health
	healthbar.value = health
	traumabar.value = health
	damagetimer.start()

func _on_damage_timer_timeout() -> void:
	damagebar.value = current_HP

func handle_stamina(stamina):
	current_stamina = stamina
	staminabar.value = stamina
