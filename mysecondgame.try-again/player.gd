extends CharacterBody2D

const SPEED := 130.0
const JUMP_VELOCITY := -300.0

@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D

func _physics_process(delta: float) -> void:
	# Gravity
	if not is_on_floor():
		velocity += get_gravity() * delta

	# Jump (ui_accept is Space/Enter by default)
	if Input.is_action_just_pressed("ui_accept") and is_on_floor():
		velocity.y = JUMP_VELOCITY

	# Input direction: -1 .. 1
	var direction: float = Input.get_axis("ui_left", "ui_right")

	# Flip sprite
	if direction > 0.0:
		animated_sprite.flip_h = false
	elif direction < 0.0:
		animated_sprite.flip_h = true

	# Animations
	if is_on_floor():
		if abs(direction) < 0.001:
			_play_anim("idle")
		else:
			_play_anim("run")
	else:
		# Use "jump" if it exists, otherwise fall back to "jumping"
		_play_anim("jump", "jumping")

	# Horizontal movement
	if abs(direction) > 0.001:
		velocity.x = direction * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0.0, SPEED)

	move_and_slide()

func _play_anim(name: String, fallback: String = "") -> void:
	# Safely play animation even if names differ
	var frames := animated_sprite.sprite_frames
	if frames:
		if frames.has_animation(name):
			animated_sprite.play(name)
			return
		if fallback != "" and frames.has_animation(fallback):
			animated_sprite.play(fallback)
