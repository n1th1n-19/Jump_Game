extends Node

#preload obstacles
var stump_scene = preload("res://scenes/stump.tscn")
var rock_scene = preload("res://scenes/rock.tscn")
var barrel_scene = preload("res://scenes/barrel.tscn")
var bird_scene = preload("res://scenes/bird.tscn")
var obstacle_types := [stump_scene, rock_scene, barrel_scene]
var obstacles : Array
var bird_heights := [250, 350]  # Adjusted for jump-only gameplay

#game variables
const DINO_START_POS := Vector2i(150, 485)
const CAM_START_POS := Vector2i(576, 324)
var difficulty
const MAX_DIFFICULTY : int = 2
var score : int
const SCORE_MODIFIER : int = 100
var high_score : int
var speed : float
const START_SPEED : float = 300  # Base speed
const MAX_SPEED : int = 800      # Max speed
const SPEED_MODIFIER : int = 3000 # Speed progression
var screen_size : Vector2i
var ground_height : int
var game_running : bool
var last_obs

# Called when the node enters the scene tree for the first time.
func _ready():
	screen_size = get_window().size
	ground_height = $Ground.get_node("Sprite2D").texture.get_height()
	$GameOver.get_node("Button").pressed.connect(_on_button_pressed)
	new_game()
	
func _on_button_pressed():
	play_button_sound()
	new_game()

func play_button_sound():
	var audio_player = AudioStreamPlayer.new()
	add_child(audio_player)
	audio_player.stream = load("res://assets/sound/abhi-maza-aayega-na-bhidu-audio-meme-download (mp3cut.net).mp3")
	audio_player.play()
	# Optional: remove the audio player after it finishes
	audio_player.finished.connect(func(): audio_player.queue_free())


func new_game():
	#reset variables
	score = 0
	show_score()
	game_running = false
	get_tree().paused = false
	difficulty = 0
	speed = START_SPEED
	
	# Play sound at the start of new_game function
	#var audio_player = AudioStreamPlayer.new()
	#add_child(audio_player)
	#audio_player.stream = load("res://assets/sound/angelwings-101soundboards.mp3")
	#audio_player.play()
	
	#delete all obstacles
	for obs in obstacles:
		obs.queue_free()
	obstacles.clear()
	last_obs = null
	
	#reset the nodes
	$Dino.position = DINO_START_POS
	$Dino.velocity = Vector2i(0, 0)
	$Camera2D.position = CAM_START_POS
	$Ground.position = Vector2i(0, 0)
	
	#reset hud and game over screen
	$HUD.get_node("StartLabel").show()
	$GameOver.hide()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	if game_running:
		#speed up and adjust difficulty
		speed = START_SPEED + score / SPEED_MODIFIER
		if speed > MAX_SPEED:
			speed = MAX_SPEED
		adjust_difficulty()
		
		#generate obstacles
		generate_obs()
		
		#move dino and camera with delta time
		var movement = speed * delta
		$Dino.position.x += movement
		$Camera2D.position.x += movement
		
		#update score with delta time
		score += speed * delta
		show_score()
		
		#update ground position
		if $Camera2D.position.x - $Ground.position.x > screen_size.x * 1.5:
			$Ground.position.x += screen_size.x
			
		#remove obstacles that have gone off screen
		for obs in obstacles:
			if obs.position.x < ($Camera2D.position.x - screen_size.x):
				remove_obs(obs)
	else:
		if Input.is_action_just_pressed("ui_accept") or Input.is_action_just_pressed("ui_up"):
			game_running = true
			$HUD.get_node("StartLabel").hide()

func generate_obs():
	#generate ground obstacles with proper spacing for 4x4 scale
	var spawn_threshold = $Camera2D.position.x + randi_range(600, 900)  # Increased spacing
	
	if obstacles.is_empty() or (last_obs != null and last_obs.position.x < spawn_threshold):
		var obs_type = obstacle_types[randi() % obstacle_types.size()]
		var obs = obs_type.instantiate()
		var obs_height = obs.get_node("Sprite2D").texture.get_height()
		var obs_scale = obs.get_node("Sprite2D").scale
		
		# Spawn ahead of camera with more spacing for 4x4 obstacles
		var obs_x : int = $Camera2D.position.x + screen_size.x + randi_range(100, 300)
		var obs_y : int = screen_size.y - ground_height - (obs_height * obs_scale.y / 2) + 5
		last_obs = obs
		add_obs(obs, obs_x, obs_y)
		
		# Bird spawning at higher difficulty (jump-friendly heights)
		if difficulty >= MAX_DIFFICULTY:
			if (randi() % 4) == 0:  # 25% chance to spawn bird
				var bird_obs = bird_scene.instantiate()
				var bird_x : int = obs_x + randi_range(400, 600)  # More spacing from ground obstacles
				var bird_y : int = bird_heights[randi() % bird_heights.size()]
				add_obs(bird_obs, bird_x, bird_y)

func add_obs(obs, x, y):
	obs.position = Vector2i(x, y)
	obs.body_entered.connect(hit_obs)
	add_child(obs)
	obstacles.append(obs)

func remove_obs(obs):
	obs.queue_free()
	obstacles.erase(obs)
	
func hit_obs(body):
	if body.name == "Dino":
		game_over()

func show_score():
	$HUD.get_node("ScoreLabel").text = "SCORE: " + str(int(score / SCORE_MODIFIER))

func check_high_score():
	if score > high_score:
		high_score = score
		$HUD.get_node("HighScoreLabel").text = "HIGH SCORE: " + str(int(high_score / SCORE_MODIFIER))

func adjust_difficulty():
	difficulty = int(score / SPEED_MODIFIER)
	if difficulty > MAX_DIFFICULTY:
		difficulty = MAX_DIFFICULTY

func game_over():
	check_high_score()
	get_tree().paused = true
	game_running = false
	var audio_player = AudioStreamPlayer.new()
	add_child(audio_player)
	audio_player.stream = load("res://assets/sound/aa-with-reverb-meme-381632 (mp3cut.net).mp3")
	audio_player.play()
	$GameOver.show()
