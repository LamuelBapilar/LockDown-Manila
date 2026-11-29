extends Control

@onready var bg = $TextureRect
@onready var fade = $ColorRect
@onready var themesfx = $PanelContainer/ThemeSFX
@onready var versionlabel = $Version

var version = "Ver. 0.5.20"
var survival_instance = "res://main/Main.tscn"

var backgrounds = [
	preload("res://Assets/Miscellaneous/background1.png"),
	preload("res://Assets/Miscellaneous/background2.png"),
	preload("res://Assets/Miscellaneous/background4.png"),
	preload("res://Assets/Miscellaneous/background5.png"),
	preload("res://Assets/Miscellaneous/background6.png")
]

var index = 0
var fade_speed = 0.3
var fading_out = false   # START FADE IN

func _ready():
	get_tree().paused = false
	fading_out = false
	fade.z_index = -1
	bg.texture = backgrounds[index]
	fade.color.a = 1.0   # start black
	themesfx.play()
	versionlabel.text = version

func _process(delta):
	if fading_out:
		fade.color.a += fade_speed * delta
		if fade.color.a >= 1.0:
			fade.color.a = 1.0
			change_bg()
			fading_out = false
	else:
		fade.color.a -= fade_speed * delta
		if fade.color.a <= 0.0:
			fade.color.a = 0.0
			await get_tree().create_timer(3).timeout
			fading_out = true

func change_bg():
	index += 1
	if index >= backgrounds.size():
		index = 0   # balik sa start after last
	bg.texture = backgrounds[index]

func _on_theme_sfx_finished() -> void:
	themesfx.play()


# --------------------
# BUTTON FUNCTIONS
# --------------------

func _on_new_game_pressed() -> void:
	pass # for future campaign


# Survival button with fade-to-black transition
func _on_survival_pressed() -> void:
	# bring fade above everything
	fade.z_index = 10
	# increase speed para mas mabilis ang fade
	var original_speed = fade_speed
	fade_speed = 1.0
	fading_out = true
	# wait hanggang maging full black
	while fade.color.a < 1.0:
		await get_tree().process_frame
	# reset fade speed
	fade.z_index = -1
	fading_out = false
	fade_speed = original_speed
	get_tree().change_scene_to_file(survival_instance)


func _on_quit_pressed() -> void:
	get_tree().quit()
