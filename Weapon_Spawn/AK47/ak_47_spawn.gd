extends Sprite2D

@onready var equip: Node2D = get_node("../Player/Weapon")
var AK47: PackedScene = preload("res://Assets/Weapons/AK47/ak_47.tscn")
var buyer: CharacterBody2D = null
var price: int = 1000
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
					equip.buy_gun(AK47)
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
			label.text = "[E] " + str(price) + " Buy AK47"


func _on_area_2d_body_exited(body: Node2D) -> void:
	if body.name == "Player":
		label.visible = false
		isActive = false
		buyer = null
