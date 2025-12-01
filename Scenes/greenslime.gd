extends CharacterBody2D

@export var move_speed := 100.0
@export var contact_damage := 15
@export var knockback_force_on_player := Vector2(500, -300)
@export var points_reward := 10 # Points given on death

# ==========================
# KNOCKBACK VARIABLES
# ==========================
@export var knockback_friction := 0.15 
var knockback_velocity: Vector2 = Vector2.ZERO
var kb_force := 600
var is_stunned := false
@export var stun_time_max := 0.3
var stun_timer := 0.0

# ==========================
# GRAVITY (STACKING)
# ==========================
@export var gravity_min := 900.0
@export var gravity_max := 2500.0
@export var gravity_growth := 3.0
@export var max_fall_speed := 900.0

# ==========================
# ONREADY
# ==========================
@onready var checker = $playerchecker
@onready var raycast = $raycast

# ==========================
# HEALTH VARIABLES
# ==========================
var max_health := 100
var current_health := 100

# movement direction
var movdir := -1
var fall_time := 0.0
var player_ref: Node2D = null 

func _ready():
	add_to_group("enemies")
	# Connect signals for player detection if the node exists
	if has_node("playerchecker"):
		var c = $playerchecker
		if not c.body_entered.is_connected(_on_checker_body_entered):
			c.body_entered.connect(_on_checker_body_entered)
		if not c.body_exited.is_connected(_on_checker_body_exited):
			c.body_exited.connect(_on_checker_body_exited)

func _physics_process(delta: float) -> void:
	# ===================
	# HANDLE STUN
	# ===================
	if is_stunned:
		stun_timer -= delta
		velocity = knockback_velocity
		knockback_velocity = knockback_velocity.lerp(Vector2.ZERO, knockback_friction)
		if stun_timer <= 0:
			is_stunned = false
		_apply_gravity_and_fall_speed(delta)
		move_and_slide()
		return
	
	# ===================
	# AI MOVEMENT
	# ===================
	if player_ref:
		# --- CHASE STATE ---
		var direction_to_player = sign(player_ref.global_position.x - global_position.x)
		if direction_to_player != 0:
			movdir = direction_to_player
	else:
		# --- PATROL STATE ---
		if is_on_wall():
			movdir *= -1
		elif not is_on_floor() or is_on_wall(): 
			movdir *= -1

	velocity.x = movdir * move_speed
	_apply_gravity_and_fall_speed(delta)

	move_and_slide()
	
	# ===================
	# COLLISION CHECKS
	# ===================
	_check_player_collision()

func _on_checker_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		player_ref = body

func _on_checker_body_exited(body: Node2D) -> void:
	if body == player_ref:
		player_ref = null

func _check_player_collision():
	for i in get_slide_collision_count():
		var collision = get_slide_collision(i)
		var collider = collision.get_collider()
		
		if collider.is_in_group("player"):
			var damage_dealt = false
			
			if collider.has_method("take_damage"):
				damage_dealt = collider.take_damage(contact_damage)
			
			if damage_dealt and collider.has_method("apply_knockback"):
				var direction_to_player = (collider.global_position - global_position).normalized()
				var force_x = 1.0 if direction_to_player.x > 0 else -1.0
				var force = Vector2(force_x * knockback_force_on_player.x, knockback_force_on_player.y)
				collider.apply_knockback(force)

func _apply_gravity_and_fall_speed(delta):
	if is_on_floor():
		fall_time = 0.0
	else:
		fall_time += delta

	var t = clamp(fall_time * gravity_growth, 0.0, 1.0)
	var dynamic_gravity = lerp(gravity_min, gravity_max, t)

	if velocity.y < -60.0:
		dynamic_gravity *= 0.6

	if not is_on_floor():
		velocity.y += dynamic_gravity * delta
		velocity.y = clamp(velocity.y, -2000.0, max_fall_speed)

# =========================================
# TAKE DAMAGE & DIE
# =========================================
func takedamage(hit_amount: int, hit_direction: Vector2 = Vector2.ZERO):
	current_health -= hit_amount
	if hit_direction == Vector2.ZERO:
		hit_direction = Vector2.LEFT
	knockback_velocity = hit_direction.normalized() * kb_force 
	is_stunned = true
	stun_timer = stun_time_max

	if current_health <= 0:
		# Add Score to Player
		get_tree().call_group("player", "add_score", points_reward)
		queue_free()
