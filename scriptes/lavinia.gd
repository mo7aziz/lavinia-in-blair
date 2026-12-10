class_name Lavinia
extends CharacterBody2D

@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var sprite_2d: Sprite2D = $Sprite2D
@onready var damage_area: Area2D = $DamageArea

const SPEED : float = 200.0
const JUMP_VELOCITY : float = -300.0

var health : int = 3
var invincible := false
var died := false

func _ready() -> void:
	damage_area.body_entered.connect(_on_damage_area_body_entered)

func _on_damage_area_body_entered(body: Node2D) -> void:
	if body is TileMapLayer and body.name == "spikes":
		take_damage()

func take_damage() -> void:
	if invincible or died:
		return
	invincible = true
	health -= 1
	print("damaged, health: ", health)

	if health <= 0:
		die()
		return

	# red flash
	var tween := create_tween()
	tween.tween_property(sprite_2d, "modulate", Color.RED, 0.1)
	tween.tween_property(sprite_2d, "modulate", Color.WHITE, 0.2)

	# blink after the red flash
	var blink := create_tween().set_loops(4)
	blink.tween_interval(0.3)
	blink.tween_property(sprite_2d, "modulate:a", 0.3, 0.1)
	blink.tween_property(sprite_2d, "modulate:a", 1.0, 0.1)

	await get_tree().create_timer(1.0).timeout
	invincible = false

	if died:
		return

	# still standing on spikes? take damage again
	for b in damage_area.get_overlapping_bodies():
		if b is TileMapLayer and b.name == "spikes":
			take_damage()
			break

func die() -> void:
	died = true
	velocity = Vector2.ZERO
	print("die")
	animation_player.play("die")

func _physics_process(delta: float) -> void:
	# Dead: no input, only gravity so she doesn't float
	if died:
		if not is_on_floor():
			velocity += get_gravity() * delta
		velocity.x = 0
		move_and_slide()
		return

	# Gravity
	if not is_on_floor():
		velocity += get_gravity() * delta

	# Jump
	if Input.is_action_just_pressed("ui_accept") and is_on_floor():
		velocity.y = JUMP_VELOCITY

	# Movement
	var direction := Input.get_axis("ui_left", "ui_right")
	if direction:
		velocity.x = direction * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)

	move_and_slide()
	update_animations(direction)

func update_animations(direction : float) -> void:
	if not is_on_floor():
		animation_player.play("jump")
	elif direction != 0:
		sprite_2d.flip_h = direction < 0
		animation_player.play("walk")
	else:
		animation_player.play("idle")
