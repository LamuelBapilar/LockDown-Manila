extends Node2D

@onready var player = $".."

# Crossair Resources
@onready var crossair = $Crossair
@onready var crossairup = $Crossair/Up
@onready var crossairdown = $Crossair/Down
@onready var crossaileft = $Crossair/Left
@onready var crossairright = $Crossair/Right

var effective_range = 0.0
var ineffective_range = effective_range * 2
var current_accuracy = 0.0
var current_recoil = 0.0
var current_range_distance = 0.0

# gun packscene

var MP5: PackedScene = preload("res://weapons/guns/mp5/mp_5.tscn")
var AK47: PackedScene = preload("res://weapons/guns/ak47/ak_47.tscn")
var M4A1: PackedScene = preload("res://weapons/guns/m4a1/m_4a_1.tscn")
var G17: PackedScene = preload("res://weapons/guns/g17/g_17.tscn")
var R870: PackedScene = preload("res://weapons/guns/r870/r_870.tscn")
var Python: PackedScene = preload("res://weapons/guns/python/python.tscn")

# throwables packscene

var Grenade: PackedScene = preload("res://weapons/throwables/grenade/grenade.tscn")
var Molotov: PackedScene = preload("res://weapons/throwables/molotov/Molotov.tscn")
var Flashbang: PackedScene = preload("res://weapons/throwables/flashbang/flashbang.tscn")

# Resource preload types	
var primary: PackedScene = G17
var secondary: PackedScene = G17
var throwable: PackedScene = Grenade

# Instances
var primary_instance: Node2D
var secondary_instance: Node2D
var throwable_instance: Node2D
var equipped_instance: Node2D
var last_gun_instance: Node2D
var queued_instance: Node2D

@onready var switch_gun: Timer = $Switch_gun
@onready var switchSFX: AudioStreamPlayer2D = $Switch_gunSFX
@onready var buySFX: AudioStreamPlayer2D = $Buy_gunSFX
@onready var weapon: Node = $"."

func _ready() -> void:
	Input.set_mouse_mode(Input.MOUSE_MODE_HIDDEN)
	primary_instance = primary.instantiate() as Node2D
	secondary_instance = secondary.instantiate() as Node2D
	throwable_instance = throwable.instantiate() as Node2D

	weapon.add_child(primary_instance)
	weapon.add_child(secondary_instance)
	weapon.add_child(throwable_instance)

	# Initial equip
	equipped_instance = primary_instance
	primary_instance.visible = true
	primary_instance.set_process(true)
	primary_instance.set_physics_process(true)

	# Disable secondary by default
	secondary_instance.visible = false
	secondary_instance.set_process(false)
	secondary_instance.set_physics_process(false)

	# Disable throwable by default
	throwable_instance.visible = false
	throwable_instance.set_process(false)
	throwable_instance.set_physics_process(false)


func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("ui_switch_gun") and !player.isReloading:
		switch_gun_equipped()
	
	if Input.is_action_just_pressed("ui_primary_gun") and !player.isReloading:
		switch_to_primary()
	
	if Input.is_action_just_pressed("ui_secondary_gun") and !player.isReloading:
		switch_to_secondary()
	
	if Input.is_action_just_pressed("ui_primary_throwable") and !player.isReloading:
		switch_throwable_equipped()
	
	if Input.is_action_just_pressed("ui_quickthrow_throwable") and !player.isReloading:
		quick_throw_throwable()
	
	# Crosshair Follow Mouse
	crossair.global_position = get_global_mouse_position() # crossair follow mouse
	crossair.global_rotation = 0 # prevent spinning of crossair
	handle_range()
	

func quick_throw_throwable() -> void:
	if throwable_instance and throwable_instance.has_method("quickthrow") and throwable_instance.canThrow:
		throwable_instance.quickthrow()

func switch_throwable_equipped() -> void:
	if switch_gun.is_stopped():
		switchSFX.play()
		switch_gun.start()
	
		# remember last gun
		if equipped_instance != throwable_instance:
			last_gun_instance = equipped_instance
	
		disable_gun(equipped_instance)
		queued_instance = throwable_instance

func switch_gun_equipped() -> void:
	if switch_gun.is_stopped():
		switchSFX.play()
		switch_gun.start()
	
		disable_gun(equipped_instance)
		queued_instance = secondary_instance if equipped_instance == primary_instance else primary_instance


func switch_to_primary() -> void:
	if switch_gun.is_stopped() and equipped_instance != primary_instance:
		switchSFX.play()
		switch_gun.start()

		disable_gun(equipped_instance)
		queued_instance = primary_instance


func switch_to_secondary() -> void:
	if switch_gun.is_stopped() and equipped_instance != secondary_instance:
		switchSFX.play()
		switch_gun.start()

		disable_gun(equipped_instance)
		queued_instance = secondary_instance


func disable_gun(gun: Node2D) -> void:
	gun.visible = false
	gun.set_process(false)
	gun.set_physics_process(false)


func enable_gun(gun: Node2D) -> void:
	gun.visible = true
	gun.set_process(true)
	gun.set_physics_process(true)


func _on_switch_gun_timeout() -> void:
	equipped_instance = queued_instance
	enable_gun(equipped_instance)

	switch_gun.stop()
	switchSFX.play()

func handle_recoil(recoil, initial_recoil, gun_range):
	effective_range = gun_range
	ineffective_range = effective_range * 2
	current_accuracy = initial_recoil
	current_recoil = recoil
	
	crossairup.offset.y -= recoil 
	crossairdown.offset.y += recoil 
	crossaileft.offset.x -= recoil 
	crossairright.offset.x += recoil 


func handle_range():
		# recommended range finder
	current_range_distance = global_position.distance_to(get_global_mouse_position())
	
	if current_range_distance < effective_range:
		crossair.texture = load("res://entities/player/assets/crosshair/Crossair_Pointer_Active.png")
	elif current_range_distance > effective_range and current_range_distance <= ineffective_range:
		crossair.texture = load("res://entities/player/assets/crosshair/Crossair_Pointer_Inactive.png")
	else:
		crossair.texture = null
	
	if current_recoil >= current_accuracy:
		crossairup.offset.y =  -current_range_distance * 0.1 - current_accuracy
		crossairdown.offset.y =  current_range_distance * 0.1 + current_accuracy
		crossaileft.offset.x =  -current_range_distance * 0.1 - current_accuracy
		crossairright.offset.x = current_range_distance * 0.1 + current_accuracy
	

func buy_gun(weapon):
	var weapon_instance = weapon.instantiate() as Node2D
	
	if equipped_instance == primary_instance:
		if primary_instance and primary_instance.is_inside_tree():
			primary_instance.queue_free() # delete the weapons node 
		primary_instance = weapon_instance
		add_child(primary_instance) # replace with the new weapon node
		equipped_instance = primary_instance 
		buySFX.play()
	else:
		if secondary_instance and secondary_instance.is_inside_tree():
			secondary_instance.queue_free() # delete the weapons nod
		secondary_instance = weapon_instance 
		add_child(secondary_instance) # replace with the new weapon node
		equipped_instance = secondary_instance
		buySFX.play()
