class_name Level
extends Node

const TREE_POS: Vector2 = Vector2(6880.0, -12128.0)

@export var player: Player
@export var jumpscare: Node2D
@export var game_over: PackedScene
@export var game_win: PackedScene
@export var photo_taker: Node2D
@export var animation_player: AnimationPlayer
@export var cutscene_player: AnimationPlayer
@export_group("ButtonIndicators")
@export var bush_button: ButtonIndicator
@export var photo_button: ButtonIndicator

var bush_offset: Vector2 = Vector2.ZERO
var photo_offset: Vector2 = Vector2.ZERO
var following: bool = false
var has_hit_checkpoint: bool = false

func _ready():
	player.player_died.connect(on_player_death)
	
	if is_instance_valid(bush_button) and is_instance_valid(photo_button):
		player.show_bush_button.connect(show_bush_button)
		player.hide_bush_button.connect(hide_bush_button)
		player.show_photo_button.connect(show_photo_button)
		player.hide_photo_button.connect(hide_photo_button)
		
	animation_player.play("fade_in")
	await cutscene_player.animation_finished
	
	var player_position: Vector2 = player.global_position
	if is_instance_valid(bush_button) and is_instance_valid(photo_button):
		bush_offset = bush_button.global_position - player_position
		photo_offset = photo_button.global_position - player_position
	following = true
	
func _physics_process(_delta):
	if not following:
		return
		
	if is_instance_valid(bush_button) and is_instance_valid(photo_button):
		bush_button.global_position = player.global_position + bush_offset
		photo_button.global_position = player.global_position + photo_offset
	
func on_player_death(killer: String) -> void:
	jumpscare.set_jumpscare_camera()
	jumpscare.play_animation(killer)
	
	await get_tree().create_timer(2).timeout
	get_tree().call_deferred("change_scene_to_packed", game_over)
	
func show_bush_button() -> void:
	bush_button.fade_in()
	
func hide_bush_button() -> void:
	bush_button.fade_out()

func show_photo_button() -> void:
	photo_button.fade_in()
	
func hide_photo_button() -> void:
	photo_button.fade_out()

func _on_checkpoint_body_entered(body):
	if body is Player and not has_hit_checkpoint:
		print("hit checkpoint")
		has_hit_checkpoint = true
		SignalController.hit_checkpoint.emit(TREE_POS)


func _on_end_trigger_body_entered(body: Node2D) -> void:
	if photo_taker.photoTaken:
		get_tree().paused = true
		animation_player.play("fade_out")
		await animation_player.animation_finished
		get_tree().paused = false
		get_tree().call_deferred("change_scene_to_packed", game_win)
