extends Node2D

func play_health() -> void:
	$Health.stream.loop = false
	if $Health.playing:
		$Health.stop()
		
	$Health.play()
	
func play_dying() -> void:
	$Dying.stream.loop = false
	if not $Dying.playing:
		$Dying.play()
		
func play_jump() -> void:
	$Jump.stream.loop = false
	if not $Jump.playing:
		$Jump.play()
		
func play_walk() -> void:
	$Walk.stream.loop = false
	if not $Walk.playing:
		$Walk.play()

func play_shift() -> void:
	$Shift.stream.loop = false
	if not $Shift.playing:
		$Shift.play()

func play_coins() -> void:
	$Coins.stream.loop = false
	if not $Coins.playing:
		$Coins.play()

func play_enemy_hurt() -> void:
	$EnemyHurt.stream.loop = false
	$EnemyHurt.stop()
	$EnemyHurt.play()
					
func stop_walk() -> void:
	$Walk.stop()
