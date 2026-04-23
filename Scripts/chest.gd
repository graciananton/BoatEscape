extends Area2D

var player: CharacterBody2D = null

@onready var sprite: Sprite2D = $Sprite2D
@onready var open_texture = preload("res://Assets/Objects/chest_later.png")
@onready var closed_texture = preload("res://Assets/Objects/chest_closed.png")
@onready var open_coins_texture = preload("res://Assets/Objects/chest_opened .png")
var opened: bool = false
var time_on_chest: float = 0.0
var time_after_chest: float = 0.0

const OPEN_TIME := 0.4
const COOLDOWN_TIME := 20.0

func _process(delta: float) -> void:
	if player and not opened:
		time_on_chest += delta
		
		if time_on_chest >= OPEN_TIME:
			AudioController.play_coins()
			sprite.texture = open_coins_texture
			opened = true
			player = null
			time_after_chest = 0.0
			State.add_coins(4)
			await get_tree().create_timer(0.5).timeout
			sprite.texture = open_texture
		
	elif opened:
		time_after_chest += delta
		
		#if time_after_chest >= COOLDOWN_TIME:
		#	sprite.texture = closed_texture
		#	opened = false
		#	time_on_chest = 0.0

func _on_body_entered(body: Node) -> void:
	if body.name == "Player" and not opened:
		player = body
		time_on_chest = 0.0

# Player leaves
func _on_body_exited(body: Node) -> void:
	if body == player:
		player = null
		time_on_chest = 0.0
