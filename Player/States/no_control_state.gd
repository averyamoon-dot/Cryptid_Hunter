extends PlayerState

func activate():
	parent.velocity = Vector2.ZERO

func process_physics(_delta) -> State:
	return null
