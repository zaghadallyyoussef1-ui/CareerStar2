class_name MatchUI

static func build(match_node, layer: CanvasLayer):
	var joy = Joystick.new()
	joy.match_node = match_node
	joy.position = Vector2(90, 720)
	layer.add_child(joy)

	make_button(match_node, layer, "باص", Vector2(1620, 880), "pass")
	make_button(match_node, layer, "بينية", Vector2(1760, 760), "through")
	make_button(match_node, layer, "عرضية", Vector2(1620, 640), "cross")
	make_button(match_node, layer, "شوط", Vector2(1760, 880), "shoot")

	var sprint = Button.new()
	sprint.text = "جري"
	sprint.position = Vector2(90, 560)
	sprint.size = Vector2(130, 90)
	sprint.button_down.connect(func(): match_node.sprint_held = true)
	sprint.button_up.connect(func(): match_node.sprint_held = false)
	layer.add_child(sprint)

	var shield = Button.new()
	shield.text = "حجز"
	shield.position = Vector2(240, 560)
	shield.size = Vector2(130, 90)
	shield.button_down.connect(func(): match_node.shield_held = true)
	shield.button_up.connect(func(): match_node.shield_held = false)
	layer.add_child(shield)

	var tackle = Button.new()
	tackle.text = "قطع"
	tackle.position = Vector2(1450, 880)
	tackle.size = Vector2(130, 90)
	tackle.pressed.connect(func(): match_node.user_player.tackle())
	layer.add_child(tackle)

static func make_button(match_node, layer, text, pos, action):
	var b = Button.new()
	b.text = text
	b.position = pos
	b.size = Vector2(130, 90)
	b.add_theme_font_size_override("font_size", 28)
	b.button_down.connect(func(): match_node.start_charge(action))
	b.button_up.connect(func(): match_node.release_charge())
	layer.add_child(b)
