extends "res://Scenes/greenslime.gd"

# Boss Specific Variables
var boss_points_reward := 50
var respawn_delay := 2.0
var difficulty_growth_damage := 10
var difficulty_growth_speed := 25.0
var difficulty_growth_health := 50
var difficulty_growth_points := 50

# --- NEW FLAG: Disables Pogo for this enemy ---
var is_pogo_immune := true

func _ready():
	super._ready() 
	
	# Make the boss BIG
	scale = Vector2(2.5, 2.5)
	
	# Initial Boss Stats
	max_health = 200
	current_health = max_health
	move_speed = 150.0 
	contact_damage = 25

func takedamage(hit_amount: int, hit_direction: Vector2 = Vector2.ZERO):
	current_health -= hit_amount
	
	if hit_direction == Vector2.ZERO:
		hit_direction = Vector2.LEFT
	knockback_velocity = hit_direction.normalized() * kb_force 
	is_stunned = true
	stun_timer = stun_time_max

	if current_health <= 0:
		_die_and_respawn()

func _die_and_respawn():
	get_tree().call_group("player", "add_score", boss_points_reward)
	
	visible = false
	set_physics_process(false) 
	
	var col_shape = $CollisionShape2D
	if col_shape:
		col_shape.set_deferred("disabled", true)
	
	boss_points_reward += difficulty_growth_points
	contact_damage += difficulty_growth_damage
	move_speed += difficulty_growth_speed
	max_health += difficulty_growth_health
	current_health = max_health 
	
	print("Boss Respawning... New Stats - HP: ", max_health)
	
	await get_tree().create_timer(respawn_delay).timeout
	
	visible = true
	set_physics_process(true)
	
	if col_shape:
		col_shape.set_deferred("disabled", false)
