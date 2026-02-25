extends TextureRect

@onready var Player: CharacterBody2D = $"../../../.."
@onready var animation_manager: Node2D = $AnimationManager
@onready var timer: Timer = $Timer

var value = null
var blink_speed := 0.5
var blink_accum := 0.0
var activated = false


func _physics_process(delta: float) -> void:
	if value != null and !activated:
		apply_debuff(value)
	
	if timer.time_left <= 3.0:
		blink_accum += delta

		if blink_accum >= blink_speed:
			visible = !visible
			blink_accum = 0.0
	else:
		visible = true
		blink_accum = 0.0

func apply_debuff(debuff):
	match debuff:
		"fracture":
			Player.fracture = true
		"bleed":
			Player.bleed = true
		"poison":
			Player.poison = true
		_:
			return

func remove_debuff(debuff):
	match debuff:
		"fracture":
			Player.fracture = false
		"bleed":
			Player.bleed = false
		"poison":
			Player.poison = false
		_:
			return

func _on_timer_timeout() -> void:
	remove_debuff(value)
	queue_free()
