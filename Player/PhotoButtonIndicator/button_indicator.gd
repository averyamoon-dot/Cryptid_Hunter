class_name ButtonIndicator
extends Sprite2D

var duration: float = 1.0
var tween: Tween

func _ready() -> void:
	modulate.a = 0

func fade_in() -> void:
	if tween: 
		tween.kill()
	tween = create_tween()
	tween.tween_property(self, "modulate:a", 1, duration)
	
func fade_out() -> void:
	if tween: 
		tween.kill()
	tween = create_tween()
	tween.tween_property(self, "modulate:a", 0, duration)
