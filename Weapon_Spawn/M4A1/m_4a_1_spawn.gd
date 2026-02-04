extends Sprite2D

@onready var equip: Node2D = get_node("../Player/Weapon")
var M4A1: PackedScene = preload("res://Assets/Weapons/M4A1/m_4a_1.tscn")
var buyer: CharacterBody2D = null
var price: int = 1200
@onready var label = $Label


var isActive: bool = false

func _ready() -> void:
	label.visible = false


func _process(_delta: float) -> void:
	if isActive:
		if Input.is_action_just_pressed("ui_interact"):
			if buyer != null and buyer.has_method("handle_points"):
				if buyer.current_points >= price:
					buyer.handle_points(price, "decrease")
					equip.buy_gun(M4A1)
				else:
					return


func _on_area_2d_body_entered(body: Node2D) -> void:
	if body.name == "Player":
		label.visible = true
		isActive = true
		buyer = body
		
		if buyer.current_points < price:
			label.text = "Need " + str(price) + " to Buy"
		else:
			label.text = "[E] " + str(price) + " Buy M4A1"


func _on_area_2d_body_exited(body: Node2D) -> void:
	if body.name == "Player":
		label.visible = false
		isActive = false
		buyer = null
