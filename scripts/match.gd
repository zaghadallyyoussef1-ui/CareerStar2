extends Node3D

var ball
var players := []
var user_player
var camera: Camera3D
var score := [0, 0]
var match_time := 0.0
var charging := ""
var charge := 0.0
var joystick_dir := Vector2.ZERO
var sprint_held := false
var shield_held := false
var hud_label: Label
var power_bar: ProgressBar
var finished := false
var user_goals := 0
var user_assists := 0
var last_scorer = null

const FORMATION = [
	["GK", -50, 0], ["LB", -38, -18], ["CB", -40, -6], ["CB", -40, 6], ["RB", -38, 18],
	["CM", -22, -12], ["CM", -24, 0], ["CM", -22, 12],
	["LW", -10, -20], ["ST", -8, 0], ["RW", -10, 20]
]

func _ready():
	build_pitch()
	ball = make_ball()
	for team in [0, 1]:
		for i in FORMATION.size():
			var role = FORMATION[i][0]
			var x = FORMATION[i][1] * (1 if team == 0 else -1)
			var z = FORMATION[i][2] * (1 if team == 0 else -1)
			if team == 0 and role == Career.position:
				user_player = make_player(team, role, Vector3(x, 0, z), true)
			else:
				make_player(team, role, Vector3(x, 0, z), false)
	if not user_player:
		user_player = players[9]
		user_player.is_user = true
	kickoff(0)
	build_camera()
	build_hud()

func make_player(team, role, pos, is_user):
	var p = Player.new()
	p.team = team
	p.role = role
	p.is_user = is_user
	p.is_keeper = role == "GK"
	p.home_position = pos
	p.position = pos
	p.ball = ball
	var col = CollisionShape3D.new()
	var shape = CapsuleShape3D.new()
	shape.radius = 0.4
	shape.height = 1.8
	col.shape = shape
	col.position.y = 0.9
	p.add_child(col)
	var mesh = MeshInstance3D.new()
	var capsule = CapsuleMesh.new()
	capsule.radius = 0.4
	capsule.height = 1.8
	mesh.mesh = capsule
	mesh.position.y = 0.9
	var mat = StandardMaterial3D.new()
	mat.albedo_color = Color(0.9, 0.1, 0.1) if team == 0 else Color(0.1, 0.2, 0.9)
	if is_user:
		mat.albedo_color = Color(1, 0.85, 0)
	mesh.material_override = mat
	p.add_child(mesh)
	add_child(p)
	players.append(p)
	return p

func make_ball():
	var b = Ball.new()
	b.position = Vector3(0, 0.22, 0)
	var col = CollisionShape3D.new()
	var shape = SphereShape3D.new()
	shape.radius = 0.22
	col.shape = shape
	b.add_child(col)
	var mesh = MeshInstance3D.new()
	mesh.name = "Mesh"
	var sphere = SphereMesh.new()
	sphere.radius = 0.22
	sphere.height = 0.44
	mesh.mesh = sphere
	var mat = StandardMaterial3D.new()
	mat.albedo_color = Color.WHITE
	mesh.material_override = mat
	b.add_child(mesh)
	add_child(b)
	return b

func build_pitch():
	var ground = StaticBody3D.new()
	var col = CollisionShape3D.new()
	var shape = BoxShape3D.new()
	shape.size = Vector3(120, 1, 80)
	col.shape = shape
	col.position.y = -0.5
	ground.add_child(col)
	var mesh = MeshInstance3D.new()
	var box = BoxMesh.new()
	box.size = Vector3(120, 1, 80)
	mesh.mesh = box
	mesh.position.y = -0.5
	var mat = StandardMaterial3D.new()
	mat.albedo_color = Color(0.15, 0.55, 0.2)
	mesh.material_override = mat
	ground.add_child(mesh)
	add_child(ground)
	var sun = DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-50, -30, 0)
	add_child(sun)

func build_camera():
	camera = Camera3D.new()
	add_child(camera)

func build_hud():
	var layer = CanvasLayer.new()
	add_child(layer)
	hud_label = Label.new()
	hud_label.position = Vector2(760, 20)
	hud_label.add_theme_font_size_override("font_size", 36)
	layer.add_child(hud_label)
	power_bar = ProgressBar.new()
	power_bar.position = Vector2(760, 980)
	power_bar.size = Vector2(400, 24)
	power_bar.max_value = 1.0
	power_bar.visible = false
	layer.add_child(power_bar)
	MatchUI.build(self, layer)

func kickoff(team):
	ball.position = Vector3.ZERO
	ball.velocity = Vector3.ZERO
	for p in players:
		p.position = p.home_position
		p.velocity = Vector3.ZERO
	var taker = players[9] if team == 0 else players[20]
	ball.owner_player = taker

func _physics_process(delta):
	if finished: return
	match_time += delta
	if match_time >= 180:
		finish_match()
		return

	if charging != "":
		charge = min(charge + delta * 1.4, 1.0)
		power_bar.value = charge
		power_bar.visible = true

	control_user(delta)

	for p in players:
		if p == user_player: continue
		var mates = players.filter(func(x): return x.team == p.team)
		var opps = players.filter(func(x): return x.team != p.team)
		AI.decide(p, ball, mates, opps, delta)

	check_pickup()
	check_goal()
	update_camera(delta)
	hud_label.text = "%s %d - %d %s   %d'" % [Career.club, score[0], score[1], "Opponent", int(match_time / 2)]

func control_user(delta):
	user_player.shielding = shield_held
	var dir = Vector3(joystick_dir.x, 0, joystick_dir.y)
	if Career.camera_mode == "pro":
		dir = dir.rotated(Vector3.UP, camera.rotation.y)
	user_player.move_towards(dir, sprint_held, delta)

func check_pickup():
	if ball.owner_player: return
	if ball.velocity.length() > 26: return
	for p in players:
		if p.global_position.distance_to(ball.global_position) < 1.1 and ball.global_position.y < 1.4:
			if p.receive_ball():
				if p == user_player and ball.last_touched_by and ball.last_touched_by.team == 0:
					pass
			return

func check_goal():
	if abs(ball.global_position.z) < 3.66 and ball.global_position.y < 2.44:
		if ball.global_position.x > 52.5:
			goal(0)
		elif ball.global_position.x < -52.5:
			goal(1)
	if abs(ball.global_position.x) > 58 or abs(ball.global_position.z) > 38:
		ball.position = Vector3(clamp(ball.global_position.x, -50, 50), 0.22, clamp(ball.global_position.z, -32, 32))
		ball.velocity = Vector3.ZERO
		ball.owner_player = null

func goal(team):
	score[team] += 1
	if ball.last_touched_by == user_player and team == 0:
		user_goals += 1
	kickoff(1 - team)

func update_camera(delta):
	var focus = ball.global_position.lerp(user_player.global_position, 0.35)
	if Career.camera_mode == "wide":
		camera.position = camera.position.lerp(focus + Vector3(0, 42, 34), 3 * delta)
		camera.look_at(focus, Vector3.UP)
	else:
		var behind = user_player.global_position - (-user_player.global_transform.basis.z) * 9 + Vector3(0, 5, 0)
		camera.position = camera.position.lerp(behind, 4 * delta)
		camera.look_at(user_player.global_position + Vector3(0, 1, 0), Vector3.UP)

func start_charge(action):
	charging = action
	charge = 0.0

func release_charge():
	if charging == "": return
	var aim = Vector3(joystick_dir.x, 0, joystick_dir.y)
	if aim.length() < 0.2:
		aim = -user_player.global_transform.basis.z
	match charging:
		"pass":
			var mate = best_teammate_in_direction(aim)
			if mate: user_player.pass_ball(mate.global_position + mate.velocity * 0.5, charge)
		"through":
			var mate = best_teammate_in_direction(aim)
			if mate: user_player.through_ball(mate.global_position + mate.velocity * 1.2 + Vector3(6, 0, 0), charge)
		"cross":
			user_player.cross_ball(Vector3(46, 0, randf_range(-6, 6)), charge)
		"shoot":
			user_player.shoot(Vector3(52.5, 0, aim.z * 3.5), charge)
	charging = ""
	power_bar.visible = false

func best_teammate_in_direction(aim):
	var best = null
	var best_score = -999.0
	for p in players:
		if p.team != 0 or p == user_player: continue
		var to = p.global_position - user_player.global_position
		var s = to.normalized().dot(aim.normalized()) * 10 - to.length() * 0.08
		if s > best_score:
			best_score = s
			best = p
	return best

func finish_match():
	finished = true
	Career.add_match_result(user_goals, user_assists)
	get_tree().change_scene_to_file("res://scenes/hub.tscn")
