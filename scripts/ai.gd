class_name AI

static func decide(p, ball, teammates: Array, opponents: Array, delta: float):
	if p.is_keeper:
		keeper(p, ball, delta)
		return

	var we_have_ball = ball.owner_player and ball.owner_player.team == p.team
	var i_have_ball = ball.owner_player == p

	if i_have_ball:
		dribble(p, ball, opponents, delta)
	elif we_have_ball:
		support_run(p, ball, teammates, delta)
	elif ball.owner_player:
		defend(p, ball, teammates, delta)
	else:
		chase_loose(p, ball, teammates, delta)

static func dribble(p, ball, opponents, delta):
	var goal_x = 52.5 if p.team == 0 else -52.5
	var target = Vector3(goal_x, 0, 0)
	var nearest = nearest_opponent(p, opponents)
	var dir = (target - p.global_position).normalized()

	# لو مدافع قرب، يعدي منه او يباصي
	if nearest and p.global_position.distance_to(nearest.global_position) < 4.0:
		if randf() < 0.02:
			var mate = best_pass_option(p, ball)
			if mate:
				p.pass_ball(mate.global_position + mate.velocity * 0.6, 0.5)
				return
		var side = Vector3(-dir.z, 0, dir.x) * (1 if randf() > 0.5 else -1)
		dir = (dir + side * 0.8).normalized()

	p.move_towards(dir, p.global_position.distance_to(target) > 25, delta)

	if abs(p.global_position.x - goal_x) < 22 and randf() < 0.03:
		p.shoot(Vector3(goal_x, 0, randf_range(-3, 3)), randf_range(0.45, 0.7))

static func support_run(p, ball, teammates, delta):
	# الفريق كله بيتحرك مع الكورة، مش كل واحد واقف في مكانه
	var shift = ball.global_position * 0.35
	var target = p.home_position + shift

	# المهاجمين يعملوا جريات ورا الدفاع
	if p.role in ["ST", "LW", "RW"]:
		var goal_x = 52.5 if p.team == 0 else -52.5
		if abs(ball.global_position.x) > 15:
			target.x = move_toward(target.x, goal_x - sign(goal_x) * 12, 18)
			target.z = p.home_position.z * 0.6

	# يفتح زاوية باص لصاحب الكورة
	var owner = ball.owner_player
	if owner and owner != p:
		var away = (p.global_position - owner.global_position).normalized()
		if p.global_position.distance_to(owner.global_position) < 8:
			target += away * 6

	go_to(p, target, delta)

static func defend(p, ball, teammates, delta):
	var owner = ball.owner_player
	# اقرب واحد بس هو اللي يضغط، والباقي يقفل وراه
	var closest = true
	for mate in teammates:
		if mate != p and not mate.is_keeper:
			if mate.global_position.distance_to(owner.global_position) < p.global_position.distance_to(owner.global_position):
				closest = false

	if closest:
		var dist = p.global_position.distance_to(owner.global_position)
		if dist > 2.2:
			p.move_towards((owner.global_position - p.global_position).normalized(), dist > 8, delta)
		else:
			# يقف قدامه ويأخره، مش بيندفع على طول
			p.move_towards((owner.global_position - p.global_position).normalized(), false, delta)
			if randf() < 0.025:
				p.tackle()
	else:
		var shift = ball.global_position * 0.3
		var target = p.home_position + shift
		# يقرب من صاحب الكورة شوية عشان يقفل الباص
		target = target.lerp(owner.global_position, 0.18)
		go_to(p, target, delta)

static func chase_loose(p, ball, teammates, delta):
	# اقرب اتنين بس يجروا على الكورة السايبة
	var closer = 0
	for mate in teammates:
		if mate != p and mate.global_position.distance_to(ball.global_position) < p.global_position.distance_to(ball.global_position):
			closer += 1
	if closer < 2:
		var predicted = ball.global_position + ball.velocity * 0.4
		p.move_towards((predicted - p.global_position).normalized(), true, delta)
	else:
		go_to(p, p.home_position + ball.global_position * 0.25, delta)

static func keeper(p, ball, delta):
	var goal_x = -52.5 if p.team == 0 else 52.5
	# بيتحرك مع الكورة على خط الجون وبيطلع لو الكورة قربت
	var out = 2.0
	var dist = abs(ball.global_position.x - goal_x)
	if dist < 18 and (not ball.owner_player or ball.owner_player.team != p.team):
		out = 6.0
	var target = Vector3(goal_x + sign(-goal_x) * -out * -1, 0, clamp(ball.global_position.z * 0.55, -3.2, 3.2))
	target.x = goal_x + (out if p.team == 0 else -out)
	go_to(p, target, delta)
	p.look_at(Vector3(ball.global_position.x, 0, ball.global_position.z), Vector3.UP)

	# يمسك او يصد الشوطة
	if ball.velocity.length() > 12 and p.global_position.distance_to(ball.global_position) < 2.4:
		if ball.velocity.length() < 20:
			ball.owner_player = p
			ball.velocity = Vector3.ZERO
		else:
			ball.velocity = Vector3(randf_range(-1, 1), 3, sign(ball.global_position.z) * 9)

static func go_to(p, target: Vector3, delta: float):
	target.y = 0
	var to = target - p.global_position
	to.y = 0
	if to.length() < 0.6:
		p.move_towards(Vector3.ZERO, false, delta)
	else:
		p.move_towards(to.normalized(), to.length() > 9, delta)

static func nearest_opponent(p, opponents):
	var best = null
	var best_dist = 999.0
	for o in opponents:
		var d = p.global_position.distance_to(o.global_position)
		if d < best_dist:
			best_dist = d
			best = o
	return best

static func best_pass_option(p, ball):
	# هيتملى من ملف الماتش، هنا بنرجع فاضي مؤقتا
	return null
