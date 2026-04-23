# Player.gd attached to Player Node as a CharacterBody2D
extends CharacterBody2D


# sets main instance attributes for Player Node
const SPEED := 400.0
const JUMP_VELOCITY := -450.0

@onready var player: AnimatedSprite2D = $AnimatedSprite2D
@onready var attack_area: Area2D = $AttackArea
var enemy: Node2D = null
var is_attacking := false
var controls_enabled := true
var experience
var health

# this function is called every time a frame passes
# the time between every frame passing is delta (e.g. 60 FPS)
func _ready() -> void:
	State.player_died.connect(_on_player_died)
	
func _physics_process(delta: float) -> void:
	# checks if player is not on floor (e.g. jumping up, falling down, mid-air)	
	if not is_on_floor():
		# get_gravity() gets the default gravity value (i.e. 980 px/s^2)
		# delta is the time duration between function calls
		
		# if delta = 60 FPS ~ 0.016 
		# get_gravity() --> Vector2(0,980) 
		# velocity += Vector2(0,980) * delta
		# every frame, the velocity increases or decreases
		velocity += get_gravity() * delta
		# velocity.x = -980 ---> -500 ---> -200 ---> -->-100 ---> 0
		# velocity.y = 0
		# this is used to bring the player down slowly

	if not controls_enabled:
		is_attacking = false
		velocity.x = 0.0
		AudioController.stop_walk()
		_update_animation(0)
		move_and_slide()
		return
		
		
	# checks if user is on floor and pressed the spacebar
	# In order to edit this, go to Project --> Project Settings ... --> Input Map 
	# this allows you to change the characters or add characters needed to move player

	if Input.is_action_pressed("jump") and is_on_floor() and not is_attacking:
		# changes the y portion of the jump velocity
		velocity.y = JUMP_VELOCITY 
		AudioController.play_jump()
		# velocity.y = (velocity.x, -400)
	
	if Input.is_action_just_pressed("shift"):
		set_collision_mask_value(2, false)
		AudioController.play_shift()
	elif Input.is_action_just_released("shift"):
		set_collision_mask_value(2, true)
	
	if Input.is_action_just_pressed("click") and is_on_floor():
		is_attacking = true
		player.play("Attack")
		for area in attack_area.get_overlapping_areas():
			area.get_parent().take_damage(State.playerDamage)
	
	is_attacking = player.animation == "Attack" and player.is_playing()
	
	var direction = 0
	
	if not is_attacking:
		direction = Input.get_axis("left", "right")
		if direction == -1 or direction == 1:
			#print("Player moving")
			AudioController.play_walk()
		else:
			AudioController.stop_walk()
			#print("Player not moving")
			
		velocity.x = direction * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
	
	_update_animation(direction)
	
	move_and_slide()

func take_damage(damage: int) -> void:
	State.take_damage(damage)

func die(reason: String = "You died.") -> void:
	State.force_death(reason)

func _on_player_died(_reason: String) -> void:
	controls_enabled = false
	is_attacking = false
	velocity = Vector2.ZERO
	AudioController.stop_walk()

func _update_animation(direction: float) -> void:
	
	if controls_enabled and player.animation == "Attack" and player.is_playing():
		return
	
	if direction > 0:
		player.flip_h = false
		player.offset = Vector2(0,0)
		attack_area.scale.x = 1
	elif direction < 0:
		player.flip_h = true
		player.offset = Vector2(-10,0)
		attack_area.scale.x = -1
	
	if is_on_floor():
		if direction != 0:
			player.play("Run")
		else:
			player.play("Idle")
	elif velocity.y < 0:
		player.play("Jump")
	else:
		player.play("Fall")
