extends Panel
@onready var back_button: Button = $Back
@onready var start_menu: Panel = $"../StartMenu"
@onready var credits_menu: Panel = $"../CreditsMenu"

func _ready():
	print(credits_menu)
	back_button.pressed.connect(_on_back_pressed)

func _on_back_pressed():
	start_menu.visible = true
	credits_menu.visible = false
	
func _on_rich_text_label_meta_clicked(meta):
	OS.shell_open(meta)
