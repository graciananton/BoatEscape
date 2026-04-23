extends Node2D

const BOAT_COST := 32
const PLAYER_LEVEL := 3
const MESSAGE_DURATION := 1.5
const BOAT_TRAVEL_DISTANCE := 180.0
const BOAT_TRAVEL_TIME := 4

signal ending_started
signal ending_finished

@onready var boat: StaticBody2D = $Boat/Boat
@onready var boat_entered: Area2D = $Boat/BoatEntered
@onready var boat_collision_shape: CollisionShape2D = $Boat/Boat/CollisionShape2D
@onready var map_edge: StaticBody2D = $Boat/MapEdge
@onready var player: CharacterBody2D = $Player
@onready var message_label: Label = $UI/MessageLabel

var ending_game := false
var message_version := 0

func _ready() -> void:
	message_label.visible = false
	boat_entered.body_entered.connect(_on_boat_body_entered)

func _on_boat_body_entered(body: Node) -> void:
	if ending_game or body != player:
		return
	
	if State.coins < BOAT_COST or State.experience < PLAYER_LEVEL:
		show_message("Need %d coins and player level %d for the boat" % [BOAT_COST,PLAYER_LEVEL])
		return
	
	_start_boat_ending()

func show_message(text: String, duration: float = MESSAGE_DURATION) -> void:
	message_version += 1
	var current_message := message_version
	
	message_label.text = text
	message_label.visible = true
	
	if duration <= 0.0:
		return
	
	await get_tree().create_timer(duration).timeout
	
	if current_message == message_version and not ending_game:
		message_label.visible = false

func _start_boat_ending() -> void:
	if ending_game:
		return
		
	ending_game = true
	print("Current experience")
	print(State.experience)
	if not State.spend_coins(BOAT_COST) or State.playerLevel < PLAYER_LEVEL:
		ending_game = false
		show_message("Need %d coins and player level %d for the boat" % [BOAT_COST, PLAYER_LEVEL])
		return
	
	ending_started.emit()
	player.velocity.x = 150.0
	await get_tree().create_timer(0.8).timeout
	player.velocity = Vector2.ZERO
	player.controls_enabled = false
	player.is_attacking = false
	map_edge.set_collision_layer_value(1, false)
	message_version += 1
	message_label.text = "You escaped!"
	message_label.visible = true
	
	
	var boat_tween := create_tween()
	boat_tween.tween_property(boat, "position:x", boat.position.x - BOAT_TRAVEL_DISTANCE, BOAT_TRAVEL_TIME).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	var player_tween := create_tween()
	player_tween.tween_property(player, "position:x", player.position.x - BOAT_TRAVEL_DISTANCE, BOAT_TRAVEL_TIME).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	await boat_tween.finished
	await get_tree().create_timer(0.6).timeout
	message_label.visible = false
	ending_finished.emit()
