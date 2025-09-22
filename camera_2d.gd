extends Camera2D

var shake_strength: float = 0.0
var shake_timer: float = 0.0
var target_offset: Vector2 = Vector2.ZERO

func camera_shake(strength: float, duration: float) -> void:
	shake_strength = strength
	shake_timer = duration

func _physics_process(delta: float) -> void:
	if shake_timer > 0:
		shake_timer -= delta

		# pick a smooth random direction
		target_offset = Vector2(randf_range(-0.1, 0.1), randf_range(-1.0, 0.0)).normalized() * randf_range(0, shake_strength)

		# interpolate towards target for smoother motion
		offset = offset.lerp(target_offset, 20.0 * delta)
	else:
		# smoothly return to zero
		offset = offset.lerp(Vector2.ZERO, 10.0 * delta)
