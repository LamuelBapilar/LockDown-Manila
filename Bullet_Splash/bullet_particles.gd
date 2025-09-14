extends CPUParticles2D

@onready var flashtimer = $PointLight2D/FlashTimer
@onready var flash = $PointLight2D
@onready var splash_sfx = $"../AudioStreamPlayer2D"

func _ready() -> void:
	var splash_pitch = randf_range(1, 1.5)
	splash_sfx.pitch_scale = splash_pitch
	splash_sfx.play()
	self.emitting = true
	flashtimer.start
	
	await get_tree().create_timer(1.5).timeout  # adjust depende sa lifetime ng particle
	queue_free()


func _on_flash_timer_timeout() -> void:
	flash.energy = 0
