extends Area2D

var time_passed: float = 0.0

func _ready():
	pass

func _process(delta):
	time_passed += delta
	
	# Move obstacle to the left relative to game speed with proper delta time
	var parent = get_parent()
	if parent != null and parent.has_method("get") and "speed" in parent:
		# Move at game speed using delta time
		position.x -= parent.speed * delta
	else:
		# Fallback speed with delta time
		position.x -= 300 * delta
	
	# Optional: Add floating animation for birds
	if has_node("Sprite2D"):
		# Simple up-down floating motion for birds
		$Sprite2D.position.y = sin(time_passed * 3.0) * 5.0
