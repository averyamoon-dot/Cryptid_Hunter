extends Area2D

@export var texture: TextureRect
@export var player: CharacterBody2D
@export var fogOpacity: float

var fogActive = false

func _ready():
	texture.visible = false
	texture.modulate.a = 0.0

func _physics_process(_delta: float) -> void:
	if fogActive:
		texture.global_position.x = player.global_position.x - 2048
		texture.global_position.y = player.global_position.y - 2048
	

func showFog():
	print("fog activate")
	fogActive = true
	texture.visible = true
	var tween = create_tween()
	tween.set_parallel()
	tween.tween_property(texture, "modulate:a", fogOpacity, 0.5)
	tween.tween_property(player.light.flashlight, "scale:y", 1.5, 0.5)
	tween.tween_property(player.light.flashlight, "scale:x", 0.6, 0.5)
	await tween.finished

func hideFog():
	print("fog deactivate")
	fogActive = false
	var tween = create_tween()
	tween.set_parallel()
	tween.tween_property(texture, "modulate:a", 0.0, 0.5)
	tween.tween_property(player.light.flashlight, "scale:y", 10.0, 0.5)
	tween.tween_property(player.light.flashlight, "scale:x", 5.0, 0.5)
	await tween.finished
	texture.visible = false

func _on_body_entered(body: Node2D) -> void:
	if body == player:
		showFog()

func _on_body_exited(body: Node2D) -> void:
	if body == player:
		hideFog()
