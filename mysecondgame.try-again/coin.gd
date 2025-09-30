extends Area2D

@export var pickup_anim_name: StringName = "pickup"  # set to "pick up" if your animation has a space

@onready var game_manager = %GameManager
@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var shape: CollisionShape2D = $CollisionShape2D
@onready var pickup_sound = $PickupSound   # work2s with AudioStreamPlayer or AudioStreamPlayer2D

var _collected := false

func _on_body_entered(_body: Node) -> void:
	if _collected:
		return
	_collected = true

	if game_manager:
		game_manager.add_point()

	# Prevent further triggers
	shape.set_deferred("disabled", true)
	set_deferred("monitoring", false)

	# Play sound
	if pickup_sound:
		pickup_sound.play()

	# Play pickup animation if present
	var has_anim := animation_player and animation_player.has_animation(pickup_anim_name)
	if has_anim:
		animation_player.play(pickup_anim_name)

	# Wait until animation (if any) finishes
	if has_anim:
		await animation_player.animation_finished
	# Wait until sound finishes (so it doesn't cut off)
	if pickup_sound and pickup_sound.playing:
		await pickup_sound.finished

	queue_free()
