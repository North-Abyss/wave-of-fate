extends CharacterBody2D

# ==========================
# MOVEMENT VARIABLES
# ==========================
@export var move_speed := 300.0
@export var acceleration := 12.0
@export var air_acceleration := 6.0

# ==========================
# GRAVITY (STACKING)
# ==========================
@export var gravity_min := 900.0
@export var gravity_max := 2500.0
@export var gravity_growth := 3.0
@export var max_fall_speed := 900.0

# ==========================
# JUMP VARIABLES
# ==========================
@export var jump_force := -750.0 
@export var coyote_time_max := 0.12
@export var jump_buffer_time_max := 0.12
@export var slash_buffer_time_max := 0.2

# ==========================
# KNOCKBACK & STUN VARIABLES
# ==========================
@export var knockback_friction := 0.15 
var knockback_velocity = Vector2.ZERO
var is_stunned = false
@export var stun_time_max := 0.3
var stun_timer := 0.0

# ==========================
# HEALTH & IMMUNITY VARIABLES
# ==========================
var max_health := 100
var current_health := 100
@export var immunity_duration := 1.0
var immunity_timer := 0.0
var is_dying := false # Flag to prevent multiple death triggers

# ==========================
# CAMERA SHAKE VARIABLES
# ==========================
@export var shake_decay := 5.0
var shake_strength := 0.0
@onready var camera = $Camera2D

# ==========================
# INTERNAL VARIABLES
# ==========================
@onready var animespirte = $AnimatedSprite2D

var coyote_time := 0.0
var jump_buffer := 0.0
var fall_time := 0.0

@onready var pivot = $pivot
@onready var SlashScene = preload("res://Scenes/slash.tscn")
var slash_buffer := 0.0

var facing_right = true

# ============================================================
# ATTACK & POGO LOGIC
# ============================================================

func attack_slash():
	# Prevent attacking while dying
	if is_dying: return

	var slash = SlashScene.instantiate()
	add_child(slash) 
	slash.global_position = pivot.global_position

	var dir := Vector2.ZERO

	if Input.is_action_pressed("up"):
		dir = Vector2.UP
	elif Input.is_action_pressed("down") and not is_on_floor():
		dir = Vector2.DOWN
	else:
		dir = Vector2.RIGHT if facing_right else Vector2.LEFT
	
	slash.initialize(dir, facing_right, self)

func pogo_jump(force: float):
	velocity.y = force
	fall_time = 0.0 

# ============================================================
# MAIN LOOP
# ============================================================

func _ready():
	current_health = max_health
	if has_node("%PauseMenu"):
		%PauseMenu.visible = false
	add_to_group("player")
	
	# Trigger Fade IN effect (Black -> Transparent)
	_play_fade_transition(true)

func _process(delta: float) -> void:
	# Camera Shake Logic
	if shake_strength > 0:
		shake_strength = lerp(shake_strength, 0.0, shake_decay * delta)
		camera.offset = Vector2(
			randf_range(-shake_strength, shake_strength),
			randf_range(-shake_strength, shake_strength)
		)
	
	# Immunity Timer & Flashing Effect (Only if not dying)
	if not is_dying:
		if immunity_timer > 0:
			immunity_timer -= delta
			# Flash the sprite
			if int(immunity_timer * 20) % 2 == 0:
				animespirte.modulate.a = 0.5
			else:
				animespirte.modulate.a = 1.0
		else:
			animespirte.modulate.a = 1.0

func _physics_process(delta):
	# If dying, stop physics logic
	if is_dying:
		velocity = Vector2.ZERO # Optional: Stop movement or apply only gravity
		move_and_slide()
		return

	if Input.is_action_just_pressed("pause"):
		_on_menu_pressed()

	# Apply friction to knockback
	if is_on_floor():
		knockback_velocity.x = lerp(knockback_velocity.x, 0.0, knockback_friction)
	else:
		knockback_velocity.x = lerp(knockback_velocity.x, 0.0, knockback_friction * 0.2)
	
	# =======================
	# STUN HANDLING
	# =======================
	if is_stunned:
		stun_timer -= delta
		if stun_timer <= 0:
			_end_stun()
			
		_apply_gravity_and_fall_speed(delta)
		velocity += knockback_velocity
		move_and_slide()
		return
		
	var move_dir := Input.get_axis("move_left", "move_right")

	# --- ANIMATION ---
	if move_dir > 0:
		animespirte.flip_h = false
		facing_right = true
	elif move_dir < 0:
		animespirte.flip_h = true
		facing_right = false

	if not is_on_floor():
		if velocity.y < 0:
			animespirte.play("jump")
		else:
			animespirte.play("fall")
	elif move_dir == 0:
		animespirte.play("idle")
	else:
		animespirte.play("walk")

	# --- HORIZONTAL MOVEMENT ---
	var target_speed := float(move_dir) * move_speed

	if is_on_floor():
		velocity.x = lerp(velocity.x, target_speed, acceleration * delta)
	else:
		velocity.x = lerp(velocity.x, target_speed, air_acceleration * delta)

	# --- GRAVITY ---
	_apply_gravity_and_fall_speed(delta)
	
	# --- TIMERS ---
	if is_on_floor():
		coyote_time = coyote_time_max
	else:
		coyote_time -= delta

	if Input.is_action_just_pressed("jump"):
		jump_buffer = jump_buffer_time_max
	else:
		jump_buffer -= delta
		
	if Input.is_action_just_pressed("attack") and slash_buffer <= 0:
		attack_slash()
		slash_buffer = slash_buffer_time_max
	else:
		slash_buffer -= delta
	
	# --- JUMP EXECUTION ---
	if jump_buffer > 0 and coyote_time > 0:
		velocity.y = jump_force
		fall_time = 0.0
		jump_buffer = 0.0
		coyote_time = 0.0

	# --- VARIABLE JUMP HEIGHT ---
	if Input.is_action_just_released("jump") and velocity.y < 0:
		velocity.y *= 0.55
	
	# --- APPLY MOVEMENT ---
	velocity += knockback_velocity
	move_and_slide()

# --- HELPER FUNCTIONS ---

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

# --- DEATH & DAMAGE FUNCTIONS ---

func take_damage(damage) -> bool:
	# Don't take damage if immune or already dying
	if immunity_timer > 0 or is_dying:
		return false
		
	current_health -= damage
	immunity_timer = immunity_duration
	apply_camera_shake(5.0)
	
	if current_health <= 0:
		die()
		
	return true

func die():
	is_dying = true
	# Optional: Stop animations or play a death animation
	animespirte.modulate.a = 1.0 # Ensure visible
	animespirte.play("idle") # Or "death" if you have one
	
	# Trigger Fade OUT effect (Transparent -> Black)
	_play_fade_transition(false)

func apply_knockback(force: Vector2):
	if not is_stunned and not is_dying:
		knockback_velocity = force
		velocity.y = force.y 
		is_stunned = true
		stun_timer = stun_time_max 
		apply_camera_shake(10.0)

func _end_stun():
	is_stunned = false
	knockback_velocity = Vector2.ZERO 

# --- TRANSITION & SHAKE ---

func apply_camera_shake(strength: float):
	shake_strength = strength

func _play_fade_transition(fade_in: bool):
	# Create a temporary CanvasLayer and ColorRect via code
	var canvas_layer = CanvasLayer.new()
	canvas_layer.layer = 100 # Ensure it's on top of everything
	add_child(canvas_layer)
	
	var color_rect = ColorRect.new()
	color_rect.color = Color.BLACK
	color_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	# Ignore mouse filter so it doesn't block inputs during fade in
	color_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE 
	canvas_layer.add_child(color_rect)
	
	var tween = create_tween()
	
	if fade_in:
		# Start Black -> Fade to Transparent
		color_rect.modulate.a = 1.0
		tween.tween_property(color_rect, "modulate:a", 0.0, 0.5) # 0.5s fade in
		tween.tween_callback(canvas_layer.queue_free) # Clean up
	else:
		# Start Transparent -> Fade to Black
		color_rect.modulate.a = 0.0
		tween.tween_property(color_rect, "modulate:a", 1.0, 1.0) # 1.0s fade out
		tween.tween_callback(func(): get_tree().reload_current_scene())

func _on_menu_pressed() -> void:
	if has_node("%PauseMenu"):
		%PauseMenu.visible = not %PauseMenu.visible

func _on_quit_pressed() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file("res://Scenes/main_menu.tscn")
