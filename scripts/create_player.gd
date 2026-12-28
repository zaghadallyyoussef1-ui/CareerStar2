extends Control

var name_input: LineEdit
var nationality_btn: Button
var position_btn: Button
var nat_index := 0
var positions = ["ST", "LW", "RW", "CAM", "CM", "CDM", "LB", "CB", "RB", "GK"]
var pos_index := 0

func _ready():
	var bg = ColorRect.new()
	bg.color = Color(0.05, 0.12, 0.08)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	var title = Label.new()
	title.text = Localization.t("player_name")
	title.position = Vector2(760, 100)
	title.add_theme_font_size_override("font_size", 48)
	add_child(title)

	name_input = LineEdit.new()
	name_input.placeholder_text = "Name"
	name_input.position = Vector2(660, 200)
	name_input.size = Vector2(600, 90)
	name_input.add_theme_font_size_override("font_size", 36)
	add_child(name_input)

	nationality_btn = make_button("", 340, func():
		nat_index = (nat_index + 1) % Clubs.NATIONALITIES.size()
		update_labels())

	position_btn = make_button("", 480, func():
		pos_index = (pos_index + 1) % positions.size()
		update_labels())

	make_button(Localization.t("continue"), 660, func():
		Career.player_name = name_input.text if name_input.text != "" else "Player"
		Career.nationality = Clubs.NATIONALITIES[nat_index]
		Career.position = positions[pos_index]
		get_tree().change_scene_to_file("res://scenes/hub.tscn"))

	update_labels()

func update_labels():
	nationality_btn.text = Localization.t("nationality") + ": " + Clubs.NATIONALITIES[nat_index]
	position_btn.text = Localization.t("position") + ": " + positions[pos_index]

func make_button(text, y, action):
	var b = Button.new()
	b.text = text
	b.position = Vector2(660, y)
	b.size = Vector2(600, 100)
	b.add_theme_font_size_override("font_size", 36)
	b.pressed.connect(action)
	add_child(b)
	return b
