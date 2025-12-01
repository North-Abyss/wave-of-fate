extends Area2D

@export var life_time = 0.2
@export var pogo_force := -600.0 

var direction := Vector2.RIGHT
var facing_right := true
var player_ref: CharacterBody2D = null 

@onready var slashani = $slashanimation
@onready var collision = $CollisionShape2D
@onready var slashroot = $"."

func initialize(dir: Vector2, facing: bool, player: CharacterBody2D):
	slashroot.visible = true
	direction = dir
	facing_right = facing
	player_ref = player

	# orientation
	if dir == Vector2.UP:
		rotation = deg_to_rad(-90)
	elif dir == Vector2.DOWN:
		rotation = deg_to_rad(90)
	elif !facing_right:
		rotation = deg_to_rad(180)
		slashani.flip_v = true
	else:
		rotation = 0
	
	slashani.play("slash")

func _ready():
	collision.disabled = false

func _process(delta):
	life_time -= delta
	if life_time <= 0:
		queue_free()

func _on_body_entered(body: Node2D) -> void:
	# Ignore self
	if body == player_ref:
		return

	# 1. Deal Damage to Enemy
	if body.has_method("takedamage"):
		body.takedamage(20, direction)
	
	# 2. Pogo Logic
	# If we hit an enemy AND we are slashing DOWN
	if (body.is_in_group("enemies") or body.has_method("takedamage")) and direction == Vector2.DOWN:
		
		# --- NEW CHECK: Block Pogo if boss is immune ---
		if "is_pogo_immune" in body and body.is_pogo_immune:
			return # Do damage, but DO NOT bounce
			
		if player_ref and player_ref.has_method("pogo_jump"):
			player_ref.pogo_jump(pogo_force)
