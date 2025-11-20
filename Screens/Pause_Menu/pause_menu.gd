extends Control

func _ready() -> void:
	self.visible = false


func _process(_delta: float) -> void:
	escape_button()


func escape_button():
	if Input.is_action_just_pressed("ui_pause"):
		if get_tree().paused == true:
			get_tree().paused = false
			self.visible = false
			Input.set_mouse_mode(Input.MOUSE_MODE_HIDDEN)
		else:
			get_tree().paused = true
			self.visible = true
			Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)


func _on_resume_pressed() -> void:
	get_tree().paused = false
	self.visible = false
	Input.set_mouse_mode(Input.MOUSE_MODE_HIDDEN)


func _on_restart_pressed() -> void:
	get_tree().paused = false
	get_tree().reload_current_scene()
	self.visible = false
	Input.set_mouse_mode(Input.MOUSE_MODE_HIDDEN)


func _on_quit_pressed() -> void:
	get_tree().quit()
