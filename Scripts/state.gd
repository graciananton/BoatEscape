extends Node

signal coins_changed(current_coins: int, max_coins: int)
signal health_changed(current_health: int)
signal max_health_changed(max_health: int)
signal player_died(reason: String)
signal experience_changed(experience: int)
signal leveled_up(level_up_requirement: int, player_level: int)
signal heals_changed(remaining: int)

const STARTING_COINS := 0
const STARTING_HEALTH := 200
const STARTING_EXPERIENCE := 0
const MAX_COINS := 50

var experience: int = STARTING_EXPERIENCE
var levelUpRequirement: int = 20
var playerLevel: int = 1
var playerDamage: int = 5
var coins: int = STARTING_COINS
var coinsMax: int = MAX_COINS
var health: int = STARTING_HEALTH
var maxHealth: int = STARTING_HEALTH
var healsRemaining: int  = 5

var is_dead := false
var death_reason := ""
var start_immediately := false

func _ready() -> void:
	reset()

func reset() -> void:
	coins = STARTING_COINS
	coinsMax = MAX_COINS
	health = STARTING_HEALTH
	experience = STARTING_EXPERIENCE
	is_dead = false
	death_reason = ""
	coins_changed.emit(coins, coinsMax)
	health_changed.emit(health)

func add_experience(amount: int)->void:
	experience = experience + amount
	if experience >= levelUpRequirement:
		maxHealth += 20
		levelUpRequirement *= 2
		playerLevel += 1
		playerDamage += 1
		experience = 0
		max_health_changed.emit(maxHealth)
		leveled_up.emit(levelUpRequirement, playerLevel)
	experience_changed.emit(experience)
	
func add_coins(amount: int) -> void:
	coins = clampi(coins + amount, 0, coinsMax)
	coins_changed.emit(coins, coinsMax)

func addCoins(amount: int) -> void:
	add_coins(amount)

func spend_coins(amount: int) -> bool:
	if coins < amount:
		return false
	
	coins -= amount
	coins_changed.emit(coins, coinsMax)
	return true



func take_damage(amount: int) -> void:
	if is_dead:
		return
	
	health = max(health - amount, 0)
	health_changed.emit(health)
	
	if health == 0:
		force_death("You ran out of health.")

func heal(amount: int) -> void:
	if is_dead:
		return
	
	var new_health: int = mini(health + amount, maxHealth)
	if new_health == health:
		return
	
	health = new_health
	health_changed.emit(health)

func takeDamage(amount: int) -> void:
	take_damage(amount)

func force_death(reason: String = "You died.") -> void:
	if is_dead:
		return
	
	is_dead = true
	death_reason = reason
	player_died.emit(death_reason)
	
