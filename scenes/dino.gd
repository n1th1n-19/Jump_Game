extends CharacterBody2D

const GRAVITY: int = 4200
const JUMP_SPEED: int = -1800  # Increased jump power for 4x4 obstacles

func _physics_process(delta):
	# Apply gravity
	velocity.y += GRAVITY * delta
	
	# Handle input and animations
	if is_on_floor():
		if not get_parent().game_running: 
			$AnimatedSprite2D.play("idle")
		else:
			# Jump input (Space, Up Arrow, or tap/click)
			if Input.is_action_just_pressed("ui_accept") or Input.is_action_just_pressed("ui_up"):
				velocity.y = JUMP_SPEED
				if has_node("JumpSound"):
					$JumpSound.play()
			else:
				$AnimatedSprite2D.play("run")
	else:
		# In air - use jump animation
		$AnimatedSprite2D.play("jump")
	
	move_and_slide()
