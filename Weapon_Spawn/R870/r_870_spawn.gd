extends Sprite2D

@onready var equip: Node2D = get_node("../Player/Weapon")
var R870: PackedScene = preload("res://Assets/Weapons/R870/r_870.tscn")
@onready var label = $Label

var isActive: bool = false

func _ready() -> void:
	label.visible = false


func _process(_delta: float) -> void:
	if isActive:
		if Input.is_action_pressed("ui_interact"):
			equip.buy_gun(R870)


func _on_area_2d_body_entered(body: Node2D) -> void:
	if body.name == "Player":
		label.visible = true
		isActive = true


func _on_area_2d_body_exited(body: Node2D) -> void:
	if body.name == "Player":
		label.visible = false
		isActive = false
