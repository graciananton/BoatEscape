extends CanvasLayer

const BOAT_COST := 32
const BOAT_EXPERIENCE := 20

@onready var health_label: Label = $HUD/Stats/HealthBar/HealthLabel
@onready var health_bar: ProgressBar = $HUD/Stats/HealthBar
@onready var coins_label: Label = $HUD/Stats/CoinsLabel
@onready var experience_label: Label = $HUD/Stats/ExperienceBar/ExperienceLabel
@onready var experience_bar: ProgressBar = $HUD/Stats/ExperienceBar
@onready var heals_label: Label = $HUD/Stats/Heals

@onready var message_label: Label = $MessageLabel
@onready var start_menu: Panel = $StartMenu
@onready var pause_menu: Panel = $PauseMenu
@onready var controls_menu: Panel = $ControlsMenu
@onready var credits_menu: Panel = $CreditsMenu
@onready var death_menu: Panel = $DeathMenu
@onready var end_menu: Panel = $EndMenu

@onready var play_button: Button = $StartMenu/MenuButtons/PlayButton
@onready var start_controls_button: Button = $StartMenu/MenuButtons/ControlsButton
@onready var start_credits_button: Button = $StartMenu/MenuButtons/CreditsButton
@onready var start_quit_button: Button = $StartMenu/MenuButtons/QuitButton
@onready var resume_button: Button = $PauseMenu/MenuButtons/ResumeButton
@onready var pause_controls_button: Button = $PauseMenu/MenuButtons/ControlsButton
@onready var pause_restart_button: Button = $PauseMenu/MenuButtons/RestartButton
@onready var pause_quit_button: Button = $PauseMenu/MenuButtons/QuitButton
@onready var controls_back_button: Button = $ControlsMenu/BackButton
@onready var credits_back_button: Button = $CreditsMenu/BackButton
@onready var credits_text: RichTextLabel = $CreditsMenu/CreditsText
@onready var death_reason_label: Label = $DeathMenu/ReasonLabel
@onready var death_play_again_button: Button = $DeathMenu/MenuButtons/PlayAgainButton
@onready var death_quit_button: Button = $DeathMenu/MenuButtons/QuitButton
@onready var end_summary_label: Label = $EndMenu/SummaryLabel
@onready var end_play_again_button: Button = $EndMenu/MenuButtons/PlayAgainButton
@onready var end_quit_button: Button = $EndMenu/MenuButtons/QuitButton

var game_started := false
var previous_menu: Panel = null

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	play_button.pressed.connect(_on_play_pressed)
	start_controls_button.pressed.connect(_on_start_controls_pressed)
	start_credits_button.pressed.connect(_on_credits_pressed)
	start_quit_button.pressed.connect(_on_quit_pressed)
	
	resume_button.pressed.connect(_resume_game)
	pause_controls_button.pressed.connect(_on_pause_controls_pressed)
	pause_restart_button.pressed.connect(_restart_game)
	pause_quit_button.pressed.connect(_on_quit_pressed)
	controls_back_button.pressed.connect(_show_previous_menu)
	credits_back_button.pressed.connect(_show_start_menu)
	credits_text.meta_clicked.connect(_on_credits_meta_clicked)
	death_play_again_button.pressed.connect(_restart_game)
	death_quit_button.pressed.connect(_on_quit_pressed)
	end_play_again_button.pressed.connect(_restart_game)
	end_quit_button.pressed.connect(_on_quit_pressed)
	
	State.health_changed.connect(_on_health_changed)
	State.max_health_changed.connect(_on_max_health_changed)
	State.coins_changed.connect(_on_coins_changed)
	State.player_died.connect(_on_player_died)
	State.experience_changed.connect(_on_experience_changed)
	State.leveled_up.connect(_on_leveled_up)
	State.heals_changed.connect(_on_heals_changed)
	
	var map_node := get_parent()
	if map_node != null:
		map_node.ending_finished.connect(_on_ending_finished)
	
	var should_start_now := State.start_immediately
	State.start_immediately = false
	State.reset()
	_refresh_stats()
	if should_start_now:
		_start_game()
	else:
		_show_start_menu()

func _input(event: InputEvent) -> void:
	if event is not InputEventKey or not event.pressed or event.echo or event.keycode != KEY_ESCAPE:
		return
	
	if controls_menu.visible:
		_show_previous_menu()
		return
	
	if credits_menu.visible:
		_show_start_menu()
		return
	
	if not game_started or death_menu.visible or end_menu.visible or _ending_is_running():
		return
	
	if get_tree().paused and pause_menu.visible:
		_resume_game()
	elif not get_tree().paused:
		_show_pause_menu()

func _on_credits_pressed() -> void:
	_hide_all_menus()
	credits_menu.visible = true
	get_tree().paused = true
	
func _on_play_pressed() -> void:
	State.reset()
	_start_game()

func _resume_game() -> void:
	_hide_all_menus()
	get_tree().paused = false

func _on_quit_pressed() -> void:
	get_tree().quit()

func _show_start_menu() -> void:
	game_started = false
	previous_menu = start_menu
	_hide_all_menus()
	start_menu.visible = true
	message_label.visible = false
	get_tree().paused = true

func _show_pause_menu() -> void:
	previous_menu = pause_menu
	_hide_all_menus()
	pause_menu.visible = true
	get_tree().paused = true

func _ending_is_running() -> bool:
	var map_node := get_parent()
	return map_node != null and bool(map_node.get("ending_game"))

func _on_start_controls_pressed() -> void:
	previous_menu = start_menu
	_show_controls_menu()

func _on_pause_controls_pressed() -> void:
	previous_menu = pause_menu
	_show_controls_menu()

func _show_controls_menu() -> void:
	_hide_all_menus()
	controls_menu.visible = true
	get_tree().paused = true

func _show_previous_menu() -> void:
	if previous_menu == pause_menu and game_started:
		_show_pause_menu()
	else:
		_show_start_menu()

func _restart_game() -> void:
	State.start_immediately = true
	get_tree().paused = false
	get_tree().reload_current_scene()

func _hide_all_menus() -> void:
	start_menu.visible = false
	pause_menu.visible = false
	controls_menu.visible = false
	credits_menu.visible = false
	death_menu.visible = false
	end_menu.visible = false

func _start_game() -> void:
	game_started = true
	_hide_all_menus()
	message_label.visible = false
	get_tree().paused = false

func _refresh_stats() -> void:
	_on_health_changed(State.health)
	_on_coins_changed(State.coins, State.coinsMax)

func _on_health_changed(current_health: int) -> void:
	health_bar.value = current_health
	health_label.text = "%d / %d" % [current_health, State.maxHealth]
	
	if current_health <= 40:
		health_bar.get_theme_stylebox("fill").bg_color = Color("c41617")
	else:
		health_bar.get_theme_stylebox("fill").bg_color = Color("448b3f")

func _on_max_health_changed(new_max: int) -> void:
	health_bar.max_value = new_max
	health_label.text = "%d / %d" % [State.health, new_max]

func _on_coins_changed(current_coins: int, max_coins: int) -> void:
	coins_label.text = " Coins: %d / 32" % [current_coins]

func _on_experience_changed(current_experience:int)->void:
	experience_bar.value = current_experience
	experience_label.text = " Level %d: %d / %d" % [State.playerLevel, current_experience, State.levelUpRequirement]

func _on_leveled_up(level_up_requirement, player_level):
	experience_bar.max_value = level_up_requirement

func _on_heals_changed(remaining: int) -> void:
	heals_label.text = " Heals: %d / 5" % remaining

func _on_player_died(reason: String) -> void:
	if end_menu.visible:
		return
	
	game_started = false
	death_reason_label.text = reason
	_hide_all_menus()
	death_menu.visible = true
	message_label.visible = false
	get_tree().paused = true

func _on_ending_finished() -> void:
	game_started = false
	end_summary_label.text = "You made it out!"
	_hide_all_menus()
	end_menu.visible = true
	message_label.visible = false
	get_tree().paused = true

func _on_credits_meta_clicked(meta: Variant) -> void:
	OS.shell_open(str(meta))
