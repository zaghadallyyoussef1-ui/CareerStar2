extends CharacterBody3D
class_name Player

var team := 0
var is_user := false
var is_keeper := false
var role := "CM"
var home_position := Vector3.ZERO
var target_position := Vector3.ZERO
var ball = null
var stamina := 100.0
var balance_loss := 0.0
var kick_cooldown := 0.0
var tackle_timer := 0.0
var sprinting := false
var shielding := false

func speed_stat() -> float:
	return 5.5 + Career.pace * 0.045

func _physics_process(delta):
	kick_cooldown = max(kick_cooldown - delta, 0)
	tackle_timer = max(tackle_timer - delta, 0)
	balance_loss = max(balance_loss - delta * 2.0, 0)

	if sprinting and velocity.length() > 1:
		stamina = max(stamina - delta * (14 - Career.stamina_stat * 0.08), 0)
	else:
		stamina = min(stamina + delta * 6, 100)

	velocity.y -= 18 * delta
	move_and_slide()
	velocity.y = 0

func move_towards(direction: Vector3, want_sprint: bool, delta: float):
	sprinting = want_sprint and stamina > 5 and not shielding
	var top = speed_stat() * (1.35 if sprinting else 1.0)
	top *= 0.65 + stamina / 100.0 * 0.35
	if ball and ball.owner_player == self:
		top *= 0.92

	if direction.length() < 0.1:
		# بيقف بالتدريج، مش بيقف فجأة
		velocity.x = move_toward(velocity.x, 0, 22 * delta)
		velocity.z = move_toward(velocity.z, 0, 22 * delta)
		return

	direction = direction.normalized()
	# كل ما تجري اسرع، اللفة تبقى اوسع واصعب
	var turn_rate = lerpf(14.0, 5.0, velocity.length() / 10.0)
	var facing = -global_transform.basis.z
	var new_facing = facing.lerp(direction, turn_rate * delta).normalized()
	look_at(global_position + new_facing, Vector3.UP)

	var accel = 16.0 if velocity.length() < top else 6.0
	velocity.x = move_toward(velocity.x, direction.x * top, accel * delta)
	velocity.z = move_toward(velocity.z, direction.z * top, accel * delta)

func error_angle() -> float:
	# الغلط بيزيد لو بتجري، او مختل توازنك، او تعبان
	var e = velocity.length() * 0.006 + balance_loss * 0.12
	e += (100 - stamina) * 0.0006
	e -= Career.balance * 0.0005
	return max(e, 0.002)

func pass_ball(target: Vector3, charge: float):
	if not ball or ball.owner_player != self or kick_cooldown > 0: return
	kick_cooldown = 0.35
	var to = target - global_position
	to.y = 0
	var dist = to.length()
	var dir = to.normalized().rotated(Vector3.UP, randf_range(-1, 1) * error_angle() * 8)
	# قوة الباص على حسب المسافة ومدة ضغطك
	var power = clamp(dist * 1.15, 6, 22) * (0.7 + charge * 0.6)
	power *= 0.85 + Career.passing * 0.003
	ball.kick(dir, power, 0.0, 0.0, self)

func through_ball(target: Vector3, charge: float):
	if not ball or ball.owner_player != self or kick_cooldown > 0: return
	kick_cooldown = 0.4
	var to = target - global_position
	to.y = 0
	var dir = to.normalized().rotated(Vector3.UP, randf_range(-1, 1) * error_angle() * 6)
	ball.kick(dir, clamp(to.length() * 1.3, 8, 26) * (0.8 + charge * 0.5), 0.0, 0.0, self)

func cross_ball(target: Vector3, charge: float):
	if not ball or ball.owner_player != self or kick_cooldown > 0: return
	kick_cooldown = 0.45
	var to = target - global_position
	to.y = 0
	var dir = to.normalized().rotated(Vector3.UP, randf_range(-1, 1) * error_angle() * 10)
	ball.kick(dir, clamp(to.length() * 0.95, 10, 24), 5.0 + charge * 4.0, 2.5, self)

func shoot(target: Vector3, charge: float):
	if not ball or ball.owner_player != self or kick_cooldown > 0: return
	kick_cooldown = 0.5
	var to = target - global_position
	to.y = 0
	# احلى قوة حوالين 0.65، فوقها الكورة تطير وتغلط
	var over = max(charge - 0.65, 0)
	var dir = to.normalized().rotated(Vector3.UP, randf_range(-1, 1) * (error_angle() * 10 + over * 0.35))
	var power = (14 + charge * 20) * (0.85 + Career.shooting * 0.003)
	var height = charge * charge * 9.0 + over * 14.0
	var curve = randf_range(-1.5, 1.5)
	ball.kick(dir, power, height, curve, self)
	balance_loss += charge * 0.5

func tackle():
	if tackle_timer > 0 or not ball: return
	tackle_timer = 0.8
	if ball.owner_player and ball.owner_player.team != team:
		var dist = global_position.distance_to(ball.global_position)
		if dist < 1.6:
			var chance = 0.45 + Career.tackling * 0.005
			if ball.owner_player.shielding:
				chance -= 0.25
			if randf() < chance:
				ball.poke_away(-global_transform.basis.z)
			else:
				balance_loss = 1.0
				velocity *= 0.2

func shoulder(other):
	if global_position.distance_to(other.global_position) > 1.2: return
	var mine = Career.strength + velocity.length() * 4
	var theirs = 65 + other.velocity.length() * 4
	if mine > theirs:
		other.balance_loss = 0.8
		other.velocity += -global_transform.basis.z * 3.0
		if ball and ball.owner_player == other and randf() < 0.5:
			ball.become_loose()
	else:
		balance_loss = 0.8

func receive_ball():
	# اول لمسة: لو الكورة جاية بسرعة وانت بتجري، ممكن تطول منك
	var incoming = ball.velocity.length()
	var control = Career.dribbling + Career.balance
	if incoming > 16 and randf() > control / 130.0:
		ball.velocity *= 0.35
		ball.owner_player = null
		return false
	ball.owner_player = self
	return true
