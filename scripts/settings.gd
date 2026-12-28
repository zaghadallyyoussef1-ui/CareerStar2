extends Control

func _ready():
	var bg = ColorRect.new()
	bg.color = Color(0.05, 0.12, 0.08)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	var title = Label.new()
	title.text = Localization.t("settings")
	title.position = Vector2(820, 80)
	title.add_theme_font_size_override("font_size", 64)
	add_child(title)

	make_option(Localization.t("language") + ": " + ("العربية" if Localization.current_language == "ar" else "English"), 240, func():
		Localization.set_language("en" if Localization.current_language == "ar" else "ar")
		get_tree().reload_current_scene())

	make_option(Localization.t("camera") + ": " + Localization.t("wide_camera" if Career.camera_mode == "wide" else "pro_camera"), 380, func():
		Career.camera_mode = "pro" if Career.camera_mode == "wide" else "wide"
		get_tree().reload_current_scene())

	make_option(Localization.t("graphics") + ": " + Career.graphics, 520, func():
		Career.graphics = "medium" if Career.graphics == "high" else "high"
		get_tree().reload_current_scene())

	make_option(Localization.t("back"), 700, func():
		get_tree().change_scene_to_file("res://scenes/main_menu.tscn"))

func make_option(text, y, action):
	var b = Button.new()
	b.text = text
	b.position = Vector2(660, y)
	b.size = Vector2(600, 100)
	b.add_theme_font_size_override("font_size", 36)
	b.pressed.connect(action)
	add_child(b)
