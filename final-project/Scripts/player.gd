# Player.gd attached to Player Node as a CharacterBody2D
extends CharacterBody2D


# sets main instance attributes for Player Node
const SPEED = 300.0
const JUMP_VELOCITY = -400.0



# this function is called every time a frame passes
# the time between every frame passing is delta (e.g. 60 FPS)
#func _ready():
#	print("Collision shape:", $CollisionShape2D.shape)
	
func _physics_process(delta: float) -> void:
	# checks if player is not on floor (e.g. jumping up, falling down, mid-air)
	
	if not is_on_floor():
		print("Player not on floor")
		# get_gravity() gets the default gravity value (i.e. 980 px/s^2)
		# delta is the time duration between function calls
		
		# if delta = 60 FPS ~ 0.016 
		# get_gravity() --> Vector2(0,980) 
		# velocity += Vector2(0,980) * delta
		# every frame, the velocity increases or decreases
		velocity += get_gravity() * delta
		print(velocity)
		# velocity.x = -980 ---> -500 ---> -200 ---> -->-100 ---> 0
		# velocity.y = 0
		# this is used to bring the player down slowly
		
		
	# checks if user is on floor and pressed the spacebar
	# In order to edit this, go to Project --> Project Settings ... --> Input Map 
	# this allows you to change the characters or add characters needed to move player

	if Input.is_action_just_pressed("jump") and is_on_floor():
		# changes the y portion of the jump velocity
		velocity.y = JUMP_VELOCITY 
		# velocity.y = (velocity.x, -400)

	# direction = 0 when no player left and right movements
	# direction = +1 when the player is moving to right
	# direction = -1 when the player is moving to the left
	# In order to edit this, go to Project --> Project Settings ... --> Input Map 
	# this allows you to change the characters or add characters needed to move player

	var direction := Input.get_axis("left", "right")
		
	# if direction = +1 (e.g. the player is moving) 
	# then it moves the player in toward velocity.x 
	# if direction = 0 or -1
	# then it moves the player from velocity.x to 0 at Speed

	if direction:
		velocity.x = direction * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)

	# this updates the frame based on velocity and speed
	move_and_slide()
