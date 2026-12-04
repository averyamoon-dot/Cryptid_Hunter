extends Node

@export var animation_player: AnimationPlayer
@export var camera: Camera2D
@export var sprite: AnimatedSprite2D
@export_group("Sounds")
@export var jumpscare_sound: AudioStream
@export var beartrap_sound: AudioStream
@export var pitfall_sound: AudioStream

func _ready():
	pass
	
func play_animation(killer: String) -> void:
	animation_player.play(killer)
	#sprite.play("jumpscare")
	#AudioController.play_sound(jumpscare_sound, 0.8, 0.8)

func set_jumpscare_camera() -> void:
	camera.make_current()
	
func play_jumpscare_sound() -> void:
	AudioController.play_sound(jumpscare_sound, 0.8, 0.8)
	
func play_beartrap_sound() -> void:
	AudioController.play_sound(jumpscare_sound)

func play_pitfall_sound() -> void:
	AudioController.play_sound(jumpscare_sound)
