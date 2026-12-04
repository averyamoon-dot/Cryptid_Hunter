extends Area2D

@export var pitfall_sound: AudioStream

func _ready() -> void:
	pass

func _on_body_entered(body: Node2D) -> void:
	if body is Player:
		AudioController.play_sound(pitfall_sound)

		body.change_state("no_control")

		var sprite = body.sprite
		var tween = create_tween().set_parallel(true)
		var duration = 1

		tween.tween_property(sprite, "scale", Vector2.ZERO, duration)
		tween.tween_property(sprite, "rotation", sprite.rotation + PI, duration)
		tween.tween_property(body, "global_position", global_position, duration)
		
		await tween.finished
		body.die("pitfall")
