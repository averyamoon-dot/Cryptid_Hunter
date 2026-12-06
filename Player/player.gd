class_name Player
extends CharacterBody2D

signal player_died(killer: String)
signal show_bush_button
signal hide_bush_button
signal show_photo_button
signal hide_photo_button

@export_category("Parameters")
@export_group("Sprinting")
@export var max_sprint_duration: float = 6.0
@export var min_sprint_threshold: float = 2.0
@export var sprint_recharge_rate: float = 1.0
@export var turn_speed: float = 4.0 # In radians
@export_group("Crouching")
@export var crouch_scale_multiplier: float = 0.9
@export var crouch_tint: Color = Color(0.679, 0.679, 0.679, 1.0)
@export var crouch_visual_speed: float = 10.0

@export_category("References")
@export var state_machine : StateMachine
@export var cryptid: Cryptid
@export var sprite: AnimatedSprite2D
@export var vision_cone: Area2D
@export var vision_ray: RayCast2D
@export var noise_emitter: NoiseEmitter
@export var audio_listener: AudioListener2D
@export var ambient_music_player: AudioStreamPlayer2D
@export var chase_music_player: AudioStreamPlayer2D


@export_category("Music")
@export var shoulda_coulda_wooda: AudioStreamOggVorbis
@export var shouldnt_cant_wont: AudioStreamOggVorbis


#Hiding variables
@onready var interactionArea: Area2D = $InteractionArea
var hiding_spot = null
var is_hidden = false

@onready var holding_lantern = false

@onready var light = $playerLight

@onready var camera: Camera2D = $Camera2D

var remaining_sprint_time: float
var facing: Vector2 = Vector2.UP
var vision_angle: float = 0.0    
var roar_position: Vector2
var cryptid_seen: bool = false
var is_crouching: bool = false
var sprite_base_scale: Vector2
var photo_button_shown: bool = false

func _ready() -> void:
	SignalController.bigfoot_roar.connect(on_bigfoot_roar)
	remaining_sprint_time = max_sprint_duration
	vision_angle = facing.angle()
	audio_listener.make_current()
	sprite_base_scale = sprite.scale
	state_machine.parent = self
	state_machine.sprite = sprite
	await get_tree().process_frame
	state_machine.initialize_state_machine()

func _process(delta):
	var sprite_target_scale = sprite_base_scale * crouch_scale_multiplier if is_crouching else sprite_base_scale
	var sprite_target_tint = crouch_tint if is_crouching else Color.WHITE
	var weight = min(crouch_visual_speed * delta, 1.0)
	sprite.scale = sprite.scale.lerp(sprite_target_scale, weight)
	sprite.modulate = sprite.modulate.lerp(sprite_target_tint, weight)
			
	var cryptid_state = cryptid.state_machine.state
	var should_show = cryptid_seen \
	and cryptid_state != cryptid.state_machine.chase_state \
	and cryptid_state != cryptid.state_machine.roar_state \
	and state_machine.state != state_machine.hiding_state

	if should_show != photo_button_shown:
		photo_button_shown = should_show
		if should_show:
			show_photo_button.emit()
		else:
			hide_photo_button.emit()
	
	if is_hidden:
		hide_bush_button.emit()

func play_animation(animation_name: String, animation_speed) -> void: 
	sprite.speed_scale = animation_speed
	if animation_name:
		sprite.play(animation_name)
	else:
		sprite.play("idle")
	
func _physics_process(delta: float) -> void:
	update_facing(delta)

func update_facing(delta: float) -> void:
	if velocity.length() > 1.0:
		facing = velocity.normalized()
		
	if vision_cone.overlaps_body(cryptid):
		vision_ray.target_position = vision_ray.to_local(cryptid.global_position)
		vision_ray.force_raycast_update()
		if vision_ray.get_collider() == cryptid:
			cryptid_seen = true
		else:
			cryptid_seen = false
	else:
		cryptid_seen = false
	
	var target_angle: float = facing.angle()
	var diff: float = angle_difference(vision_angle, target_angle)
	var max_step: float = turn_speed * delta
	vision_angle += clampf(diff, -max_step, max_step)
	
	rotation = vision_angle



func die(killer: String):
	player_died.emit(killer)

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("debug_1"):
		enter_chase()
	if event.is_action_pressed("debug_2"):
		exit_chase()
func enter_chase() -> void:
	if chase_music_player.volume_db < -50 or !chase_music_player.playing:
		chase_music_player.stream = shouldnt_cant_wont
		chase_music_player.play()
		chase_music_player.volume_db = 0
		ambient_music_player.volume_db = -1
		while ambient_music_player.volume_db > -70 and ambient_music_player.volume_db <= -1:
			ambient_music_player.volume_db = move_toward(ambient_music_player.volume_db, -80.0, 1)
			await get_tree().create_timer(0.1).timeout
		ambient_music_player.volume_db = -80
	else:
		ambient_music_player.volume_db = -80
		while chase_music_player.volume_db < -10:
			chase_music_player.volume_db = move_toward(chase_music_player.volume_db, 0.0, 2)
			await get_tree().create_timer(0.1).timeout
		chase_music_player.volume_db = 0
func exit_chase() -> void:
	chase_music_player.volume_db = -1
	ambient_music_player.volume_db = -80
	while chase_music_player.volume_db > -70 and chase_music_player.volume_db <= -1:
		ambient_music_player.volume_db = move_toward(ambient_music_player.volume_db, 0.0, 2)
		chase_music_player.volume_db = move_toward(chase_music_player.volume_db, -80.0, 0.5)
		await get_tree().create_timer(0.1).timeout
	ambient_music_player.volume_db = 0
	if chase_music_player.volume_db <= -70:
		chase_music_player.stop()

func _on_interaction_area_area_entered(area: Area2D) -> void:
	if HideableObjects.hideableObjects.has(area):
		show_bush_button.emit()
		hiding_spot = area
		area.light.visible = true

func _on_interaction_area_area_exited(area: Area2D) -> void:
	if hiding_spot == area:
		hide_bush_button.emit()
		area.light.visible = false
		hiding_spot = null
		
func on_bigfoot_roar(pos: Vector2) -> void:
	roar_position = pos
	state_machine.change_state(state_machine.looking_state)
	
func change_state(state_name : String):
	match state_name:
		"idle":
			state_machine.call_deferred("change_state",state_machine.idle_state)
		"walk_cutscene":
			state_machine.call_deferred("change_state",state_machine.walk_cutscene_state)
		"no_control":
			state_machine.call_deferred("change_state",state_machine.no_control_state)
