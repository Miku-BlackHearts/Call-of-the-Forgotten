extends CharacterBody2D

var health = 100
var speed = 200
var gravity = 600
var jump = 500
var respawning: bool = false
var idle_timer: float = 0.0

@onready var animated_sprite = $AnimatedSprite2D
@onready var collision_shape = $CollisionShape2D
var start_position: Vector2

var was_in_air: bool = false
var is_idle_animation_playing: bool = false

func _ready() -> void:
	start_position = global_position
	animated_sprite.stop()

func _physics_process(delta):
	if not respawning:
		_update_animations()
		velocity.y += gravity * delta
		move_character()
		_jump()
		move_and_slide()
	
	if Input.is_action_just_pressed("Menu"):
		get_tree().change_scene_to_file("res://Menu_in_game.tscn")
	if Input.is_action_just_pressed("exit"):
		get_tree().quit()

func move_character() -> void:
	var direction: float = Input.get_action_strength("Player_right") - Input.get_action_strength("Player_left")
	velocity.x = direction * speed
	if direction != 0:
		idle_timer = 0
		is_idle_animation_playing = false

func _jump() -> void:
	if is_on_floor():
		if Input.is_action_just_pressed("Player_jump"):
			velocity.y = -jump
			idle_timer = 0
			is_idle_animation_playing = false
	else:
		idle_timer = 0
		is_idle_animation_playing = false

func on_spike_hit() -> void:
	if respawning:
		return
	
	respawning = true
	health = 0
	animated_sprite.play("Death")
	await get_tree().create_timer(1.0).timeout
	
	if collision_shape:
		collision_shape.set_deferred("disabled", true)

	velocity = Vector2.ZERO
	await get_tree().create_timer(0.1).timeout

	global_position = start_position
	velocity = Vector2.ZERO

	await get_tree().create_timer(0.1).timeout
	
	if collision_shape:
		collision_shape.set_deferred("disabled", false)

	health = 100
	respawning = false
	was_in_air = false
	idle_timer = 0
	is_idle_animation_playing = false
	animated_sprite.stop()

func _update_animations() -> void:
	if respawning:
		return
	
	var is_moving: bool = abs(velocity.x) > 0.1
	var is_falling: bool = not is_on_floor() and velocity.y > 0
	var is_jumping: bool = not is_on_floor() and velocity.y < 0
	
	if is_on_floor() and was_in_air:
		was_in_air = false
		idle_timer = 0
		is_idle_animation_playing = false
	elif not is_on_floor():
		was_in_air = true
		idle_timer = 0
		is_idle_animation_playing = false
	
	if is_jumping:
		animated_sprite.play("Jump")
		idle_timer = 0
		is_idle_animation_playing = false
	elif is_falling:
		animated_sprite.play("Fall down")
		idle_timer = 0
		is_idle_animation_playing = false
	elif is_moving:
		if velocity.x > 0:
			animated_sprite.play("Walk right")
		else:
			animated_sprite.play("Walk left")
		idle_timer = 0
		is_idle_animation_playing = false
	else:
		if is_on_floor():
			idle_timer += get_physics_process_delta_time()
			if idle_timer >= 30.0 and not is_idle_animation_playing:
				animated_sprite.play("Idle")
				is_idle_animation_playing = true
			elif idle_timer < 30.0 and animated_sprite.is_playing():
				animated_sprite.stop()
		else:
			animated_sprite.stop()
