extends CharacterBody2D
const HURT_FLASH_COLOR := Color(1, 0.45, 0.45, 1)
const NORMAL_COLOR := Color(1, 1, 1, 1)

var speed:int = 200
var direction: Vector2 = Vector2.ONE
var attack_range = 75
var player: Node2D = null
var health: int = 50
var is_dead := false
var timer
var waiting_to_attack = false

signal died

@onready var GroundCheck: RayCast2D = $GroundCheck
@onready var StraightDownCheck: RayCast2D = $StraightDownCheck
@onready var WallCheck: RayCast2D = $WallCheck
@onready var CheckLeft: RayCast2D = $"Player checks/PlayerCheckLeft"
@onready var CheckRight: RayCast2D = $"Player checks/PlayerCheckRight"
@onready var monster: AnimatedSprite2D = $Monster
@onready var attack_area: Area2D = $AttackArea
@onready var hitbox: Area2D = $Hitbox
@onready var body_collision: CollisionShape2D = $CollisionShape2D
@onready var attack_collision: CollisionShape2D = $AttackArea/CollisionShape2D
@onready var hitbox_collision: CollisionShape2D = $Hitbox/CollisionShape2D

var flash_tween: Tween

func _ready() -> void:
	player = get_tree().get_first_node_in_group("Player")
	monster.sprite_frames.set_animation_loop(&"Die", false)
	if global_position == Vector2.ZERO:
		hide()
		set_physics_process(false)
	else:
		monster.play("Idle")
	monster.animation_finished.connect(_on_monster_animation_finished)
	timer = get_tree().get_first_node_in_group("Timer")

func update_rays() -> void:
	GroundCheck.target_position.x = 20 * direction.x
	WallCheck.target_position.x = 85 * direction.x
	
func _physics_process(delta: float) -> void:
	if is_dead:
		return
	
	if not is_on_floor():
		velocity.y += 980 * delta
	
	if not GroundCheck.is_colliding() and StraightDownCheck.is_colliding():
		direction.x *= -1
		update_rays()
	if WallCheck.is_colliding():
		direction.x *= -1
		update_rays()
		
	if player == null or waiting_to_attack:
		move_and_slide()
		return
	
	if CheckLeft.is_colliding() and CheckLeft.get_collider() == player:
		var hit_distance = global_position.distance_to(CheckLeft.get_collision_point())
		if hit_distance <= attack_range:
			velocity.x = 0
			monster.flip_h = false
			attack_area.scale.x = 1
			if not monster.animation == "Attack" and attack_area.get_overlapping_areas().size() > 0:
				monster.play("Attack")
				player.take_damage(4)
		else:
			var move_dir = (player.global_position - global_position).normalized()
			velocity.x = -move_dir.x * speed
			_update_animation(-move_dir.x)
	elif CheckRight.is_colliding() and CheckRight.get_collider() == player:
		var hit_distance = global_position.distance_to(CheckRight.get_collision_point())
		if hit_distance <= attack_range:
			velocity.x = 0
			monster.flip_h = true
			attack_area.scale.x = -1
			if not monster.animation == "Attack" and attack_area.get_overlapping_areas().size() > 0:
				monster.play("Attack")
				player.take_damage(4)
		else:
			var move_dir = (player.global_position - global_position).normalized()
			velocity.x = move_dir.x * speed
			_update_animation(move_dir.x)
	else:
		velocity.x = 0
		_update_animation(0)
		
	move_and_slide()

func _on_monster_animation_finished() -> void:
	if is_dead and monster.animation == "Die":
		died.emit()
		return
	
	if monster.animation == "Attack":
		waiting_to_attack = true
		monster.play("Idle")
		await get_tree().create_timer(0.5).timeout
		waiting_to_attack = false

func take_damage(damage: int) -> void:
	print("Taking damage")
	print(damage)
	print(health)
	if is_dead:
		return
	
	health -= damage
	if health <= 0:
		_die()
		return
	
	_flash_hurt()
	AudioController.play_enemy_hurt()

func _die() -> void:
	AudioController.play_dying()
	State.add_experience(4)
	timer.wait_time = 30
	is_dead = true
	velocity = Vector2.ZERO
	set_physics_process(false)
	collision_layer = 0
	attack_area.set_deferred("monitoring", false)
	hitbox.set_deferred("monitoring", false)
	body_collision.set_deferred("disabled", true)
	attack_collision.set_deferred("disabled", true)
	hitbox_collision.set_deferred("disabled", true)
	_flash_hurt()
	AudioController.play_enemy_hurt()
	monster.play("Die")

func _flash_hurt() -> void:
	if flash_tween != null:
		flash_tween.kill()
	
	monster.modulate = HURT_FLASH_COLOR
	flash_tween = create_tween()
	flash_tween.tween_property(monster, "modulate", NORMAL_COLOR, 0.14)

func _update_animation(direction: float) -> void:
	if is_dead:
		return
	
	if direction > 0:
		monster.flip_h = true
		attack_area.scale.x = -1
	elif direction < 0:
		monster.flip_h = false
		attack_area.scale.x = 1
	
	if is_on_floor():
		if direction != 0:
			monster.play("Walk")
		else:
			monster.play("Idle")
