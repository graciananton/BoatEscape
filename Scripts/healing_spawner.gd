extends Area2D

var is_healing = false
var player_inside = false

func _ready() -> void:
	pass

func _on_body_entered(body: Node2D) -> void:
	print("body entered: ", body.name)
	player_inside = true

func _on_body_exited(body: Node2D) -> void:
	player_inside = false

func _process(delta: float) -> void:
	if player_inside and State.health < 200 and State.healsRemaining > 0 and Input.is_action_just_pressed("enter"):
		AudioController.play_health()
		State.heal(1000)
		State.healsRemaining -= 1
		State.heals_changed.emit(State.healsRemaining)
