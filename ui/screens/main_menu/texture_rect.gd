extends TextureRect

var speed = Vector2(10, 6)
var dir = Vector2(1, 1)

var screen_size: Vector2
var limit: Vector2


func _ready():
	await get_tree().process_frame
	var texture_size = get_rect().size
	screen_size = get_viewport_rect().size
	limit = Vector2(max(0.0, texture_size.x - screen_size.x), max(0.0, texture_size.y - screen_size.y))

func _process(delta):
	if limit.x <= 0 and limit.y <= 0:
		return # Image already fits or smaller 
	
	position += speed * dir * delta
	
	if limit.x > 0:
		if position.x <= -limit.x or position.x >= 0:
			dir.x *= -1
	
	if limit.y > 0:
		if position.y <= -limit.y or position.y >= 0:
			dir.y *= -1
