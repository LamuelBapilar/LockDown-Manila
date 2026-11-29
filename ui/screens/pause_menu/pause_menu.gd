extends Control

var start_pos: Vector2
var hidden_pos: Vector2

@onready var player = $"../../.."
@onready var blackscreen = $BlackScreen
@onready var papersfx = $PanelContainer/PaperSFX
@onready var writingsfx = $PanelContainer/WritingSFX
@onready var gameoversfx = $PanelContainer/GameoverSFX

@onready var headerlabel = $PanelContainer/VBoxContainer/Pause
@onready var resumebutton = $PanelContainer/VBoxContainer/VBoxContainer2/Resume

var isGameover = false

func _ready() -> void:
	start_pos = position
	hidden_pos = start_pos + Vector2(0, 750) 
	position = hidden_pos
	
	self.visible = false
	blackscreen.visible = false
	blackscreen.modulate.a = 0
	
	get_tree().paused = false
	close_menu()



func _process(_delta: float) -> void:
	escape_button()
	gameover()

func gameover():
	if !player.isAlive and !isGameover:
		isGameover = true
		headerlabel.text = "You Are Dead"
		resumebutton.visible = false
		gameoversfx.play()
		open_menu()

func escape_button():
	
	if Input.is_action_just_pressed("ui_pause") and player.isAlive:
		if get_tree().paused:
			close_menu()
		else:
			open_menu()


func _on_resume_pressed() -> void:
	writingsfx.play()
	close_menu()


func _on_restart_pressed() -> void:
	writingsfx.play()
	get_tree().paused = false
	blackscreen.visible = true
	var tween = create_tween()
	tween.tween_property(blackscreen, "modulate:a", 1.0, 1) # fade to black 0.5 sec
	tween.finished.connect(func():
		get_tree().reload_current_scene()
	)



func _on_quit_pressed() -> void:
	writingsfx.play()
	blackscreen.visible = true
	var tween = create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tween.tween_property(blackscreen, "modulate:a", 1.0, 1) # fade to black 0.5 sec
	tween.finished.connect(func():
		get_tree().paused = false
		get_tree().change_scene_to_file("res://ui/screens/main_menu/main_menu.tscn")
	)


func open_menu():
	papersfx.play()
	get_tree().paused = true
	self.visible = true
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)

	var tween = create_tween()
	tween.tween_property(self, "position", start_pos, 0.5) # slide up


func close_menu():
	papersfx.play()
	get_tree().paused = false
	Input.set_mouse_mode(Input.MOUSE_MODE_HIDDEN)

	var tween = create_tween()
	tween.tween_property(self, "position", hidden_pos, 0.5) 
	tween.finished.connect(func():
		self.visible = false
	)
