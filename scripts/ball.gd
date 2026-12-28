extends CharacterBody3D
class_name Ball

var spin := Vector3.ZERO
var owner_player = null
var last_touched_by = null

const GRAVITY := 18.0
const GROUND_FRICTION := 0.92
const AIR_DRAG := 0.995
const BOUNCE := 0.55

func _physics_process(delta):
	if owner_player:
		var ahead = -owner_player.global_transform.basis.z
		var distance = 0.55 + owner_player.velocity.length() * 0.09
		var target = owner_player.global_position + ahead * distance
		target.y = 0.22
		global_position = global_position.lerp(target, 18 * delta)
		velocity = Vector3.ZERO
		_rotate_ball(delta)
		return

	velocity.y -= GRAVITY * delta
	velocity += spin.cross(velocity) * 0.012 * delta
	velocity *= AIR_DRAG
	move_and_slide()

	if is_on_floor():
		velocity.y = -velocity.y * BOUNCE if abs(velocity.y) > 2.0 else 0.0
		velocity.x *= GROUND_FRICTION
		velocity.z *= GROUND_FRICTION
		spin *= 0.9
		if Vector2(velocity.x, velocity.z).length() < 0.15:
			velocity.x = 0
			velocity.z = 0

	_rotate_ball(delta)

func _rotate_ball(delta):
	var flat = Vector2(velocity.x, velocity.z)
	if flat.length() > 0.1:
		var axis = Vector3(flat.y, 0, -flat.x).normalized()
		$Mesh.rotate(axis, flat.length() * delta / 0.22)

func kick(direction: Vector3, power: float, height: float, curve: float, by_player):
	owner_player = null
	last_touched_by = by_player
	velocity = direction.normalized() * power
	velocity.y = height
	spin = Vector3.UP * curve

func become_loose():
	owner_player = null
	velocity = Vector3.ZERO

func poke_away(direction: Vector3):
	owner_player = null
	velocity = direction.normalized() * 5.0
	velocity.y = 1.0
