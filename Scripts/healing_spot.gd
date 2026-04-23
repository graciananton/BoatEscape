extends Area2D

const HEAL_AMOUNT := 12
const HEAL_INTERVAL := 0.4

var player_inside := false
var heal_timer := 0.0

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

func _process(delta: float) -> void:
	if not player_inside or State.is_dead or State.health >= State.STARTING_HEALTH:
		heal_timer = 0.0
		return
	
	heal_timer += delta
	if heal_timer >= HEAL_INTERVAL:
		heal_timer = 0.0
		State.heal(HEAL_AMOUNT)

func _on_body_entered(body: Node) -> void:
	if body.is_in_group("Player"):
		player_inside = true

func _on_body_exited(body: Node) -> void:
	if body.is_in_group("Player"):
		player_inside = false
		heal_timer = 0.0
