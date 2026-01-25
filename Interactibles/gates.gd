extends Node2D

@onready var label = $Label
@onready var leftgate = $LeftGate
@onready var rightgate = $RightGate
@onready var gatesfx = $GateSFX
@onready var navregion = $navigation


var user_array = []
var price: int = 3000
var speed = 3.0
var isActive: bool = false
var isBought: bool = false
var isOpen = false
var buyer: CharacterBody2D = null

func _ready() -> void:
	label.visible =  false
	navregion.enabled = false

func _process(delta: float) -> void:
	open_close()
	buy()

func buy ():
	if isActive:
		if Input.is_action_just_pressed("ui_interact") and !isBought:
			if buyer != null and buyer.has_method("handle_points"):
				if buyer.current_points >= price:
					buyer.handle_points(price, "decrease")
					navregion.enabled = true
					isBought = true
					
				else:
					return


func open_close():
	var delta = get_process_delta_time()
	var should_open = user_array.size() > 0 and isBought

	if should_open:
		leftgate.position.x = lerp(leftgate.position.x, -100.0, speed * delta)
		rightgate.position.x = lerp(rightgate.position.x, 100.0, speed * delta)
	else:
		leftgate.position.x = lerp(leftgate.position.x, -47.0, speed * delta)
		rightgate.position.x = lerp(rightgate.position.x, 47.0, speed * delta)

	if should_open != isOpen:
		gatesfx.play()
		isOpen = should_open


func _on_area_2d_body_entered(body: Node2D) -> void:
	user_array.append(body)
	if body.name == "Player":
		label.visible = true
		isActive = true
		buyer = body
		
		if buyer.current_points < price and !isBought:
			label.text = "Need " + str(price) + " to Activate"
		elif buyer.current_points > price and !isBought:
			label.text = "[E] " + str(price) + " to Activate"
		else: 
			label.text = ""


func _on_area_2d_body_exited(body: Node2D) -> void:
	user_array.erase(body)
	if body.name == "Player":
		label.visible = false
		isActive = false
		buyer = null
