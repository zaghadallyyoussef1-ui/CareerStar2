extends Control

func _ready():
	var bg = ColorRect.new()
	bg.color = Color(0.05, 0.12, 0.08)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	var title = Label.new()
	title.text = "CAREER STAR"
	title.position = Vector2(660, 140)
	title.add_theme_font_size_override("font_size", 90)
	add_child(title)

	make_button(Localization.t("start_game"), 380, func():
		get_tree().change_scene_to_file("res://scenes/create_player.tscn"))
	make_button(Localization.t("settings"), 520, func():
		get_tree().change_scene_to_file("res://scenes/settings.tscn"))
	make_button(Localization.t("exit"), 660, func():
		get_tree().quit())

func make_button(text, y, action):
	var b = Button.new()
	b.text = text
	b.position = Vector2(760, y)
	b.size = Vector2(400, 100)
	b.add_theme_font_size_override("font_size", 40)
	b.pressed.connect(action)
	add_child(b)
