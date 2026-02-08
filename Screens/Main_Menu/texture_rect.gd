extends TextureRect

var speed = Vector2(10, 6)
var dir = Vector2(1, 1)

var screen_size
var limit

func _ready():
	await get_tree().process_frame
	screen_size = get_viewport_rect().size
	limit = get_rect().size - screen_size

func _process(delta):
	position += speed * dir * delta

	if position.x <= -limit.x or position.x >= 0:
		dir.x *= -1

	if position.y <= -limit.y or position.y >= 0:
		dir.y *= -1
