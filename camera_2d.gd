extends Camera2D

var shake_strength := 0.0
var shake_timer := 0.0
var shake_offset := Vector2.ZERO

var aim_offset := Vector2.ZERO

var user_range := 1.5
var zoom_speed := 5.0

var max_mouse_offset := 100.0
var mouse_follow_speed := 1.0

func camera_shake(strength: float, duration: float) -> void:
	shake_strength = strength
	shake_timer = duration

func userAim(target_range: float) -> void:
	zoom = zoom.lerp(
		Vector2(target_range, target_range),
		zoom_speed * get_physics_process_delta_time()
	)

func _physics_process(delta: float) -> void:
	userAim(user_range)

	# ---------- AIM CAMERA (STABLE) ----------
	if Input.is_action_pressed("ui_aim"):
		var dir = get_global_mouse_position() - global_position
		var range = max_mouse_offset / zoom.x

		if dir.length() > range:
			dir = dir.normalized() * range

		aim_offset = aim_offset.lerp(dir, mouse_follow_speed * delta)
	else:
		aim_offset = aim_offset.lerp(Vector2.ZERO, 10.0 * delta)

	# ---------- CAMERA SHAKE ----------
	if shake_timer > 0.0:
		shake_timer -= delta

		var rand_dir = Vector2(
			randf_range(-1.0, 1.0),
			randf_range(-1.0, 1.0)
		).normalized()

		shake_offset = shake_offset.lerp(
			rand_dir * shake_strength,
			15.0 * delta
		)
	else:
		shake_offset = shake_offset.lerp(Vector2.ZERO, 12.0 * delta)

	# ---------- FINAL OFFSET ----------
	offset = aim_offset + shake_offset
