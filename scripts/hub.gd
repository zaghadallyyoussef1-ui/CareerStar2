extends Control

var info: Label
var offers_box: VBoxContainer

func _ready():
	var bg = ColorRect.new()
	bg.color = Color(0.05, 0.12, 0.08)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	info = Label.new()
	info.position = Vector2(120, 60)
	info.add_theme_font_size_override("font_size", 36)
	add_child(info)

	offers_box = VBoxContainer.new()
	offers_box.position = Vector2(1150, 180)
	offers_box.size = Vector2(650, 700)
	add_child(offers_box)

	make_button(Localization.t("play_match"), 480, func():
		get_tree().change_scene_to_file("res://scenes/match.tscn"))
	make_button(Localization.t("train") + " Pace", 600, func():
		Career.train("pace")
		refresh())
	make_button(Localization.t("train") + " Shooting", 720, func():
		Career.train("shooting")
		refresh())
	make_button(Localization.t("offers"), 840, func():
		show_offers())

	refresh()

func refresh():
	var callup = Career.national_team_callup()
	info.text = "%s  (%s)\n%s - %s\nRating: %d   Age: %d\nGoals: %d   Assists: %d   Matches: %d\nMoney: %d   Fame: %d\nPace %d  Shooting %d  Passing %d\nBalance %d  Strength %d  Tackling %d%s" % [
		Career.player_name, Career.position, Career.club, Career.league,
		Career.rating, Career.age, Career.goals, Career.assists, Career.matches,
		Career.money, Career.fame, Career.pace, Career.shooting, Career.passing,
		Career.balance, Career.strength, Career.tackling,
		("\nNational Team: " + callup) if callup != "" else ""
	]

func show_offers():
	for child in offers_box.get_children():
		child.queue_free()
	for offer in Career.get_offers():
		var b = Button.new()
		b.text = offer["club"] + " - " + offer["league"]
		b.custom_minimum_size = Vector2(650, 90)
		b.add_theme_font_size_override("font_size", 30)
		b.pressed.connect(func():
			Career.accept_offer(offer)
			refresh()
			show_offers())
		offers_box.add_child(b)

func make_button(text, y, action):
	var b = Button.new()
	b.text = text
	b.position = Vector2(120, y)
	b.size = Vector2(500, 100)
	b.add_theme_font_size_override("font_size", 36)
	b.pressed.connect(action)
	add_child(b)
