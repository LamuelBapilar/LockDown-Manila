extends CPUParticles2D

func _ready() -> void:
	self.emitting = true
	await get_tree().create_timer(1.5).timeout  # adjust depende sa lifetime ng particle
	queue_free()
