extends CharacterBody2D

const TILE = 32
const SPEED = 120

var target = Vector2.ZERO
var held = []
var facing = Vector2.DOWN
signal step_finished

@onready var sprite = $AnimatedSprite2D
@onready var ray = $RayCast2D

func _ready():
	if GameState.saved_position != null:
		position = GameState.saved_position
	else: position = (position / TILE).floor() * TILE + Vector2(TILE / 2, TILE / 2)
	target = position

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("move_left"): 
		held.erase('move_left')
		held.append('move_left')
	if event.is_action_released('move_left'): held.erase('move_left')
	
	if event.is_action_pressed('move_right'): 
		held.erase('move_right')
		held.append('move_right')
	if event.is_action_released('move_right'): held.erase('move_right')
	
	if event.is_action_pressed("move_up"): 
		held.erase('move_up')
		held.append('move_up')
	if event.is_action_released('move_up'): held.erase('move_up')
	
	if event.is_action_pressed('move_down'): 
		held.erase('move_down')
		held.append('move_down')
	if event.is_action_released('move_down'): held.erase('move_down')
	
	if event.is_action_pressed("interact") and Textbox.open == false:
		ray.target_position = facing * TILE
		ray.force_raycast_update()
		if ray.is_colliding():
			var thing = ray.get_collider()
			if thing.has_method("interact"):
				thing.interact()

func _physics_process(delta):
	if position == target and held.is_empty() == false and Textbox.open == false:
		var direction = Vector2.ZERO
		if held.back() == "move_left":
			direction = Vector2.LEFT
			sprite.animation = "walk_left"
		elif held.back() == 'move_right':
			direction = Vector2.RIGHT
			sprite.animation = "walk_right"
		elif held.back() == 'move_up':
			direction = Vector2.UP
			sprite.animation = "walk_up"
		elif held.back() == "move_down":
			direction = Vector2.DOWN
			sprite.animation = "walk_down"
		facing = direction

		if direction != Vector2.ZERO and not test_move(transform, direction * TILE):
			target = position + direction * TILE
			sprite.play()
		else:
			sprite.stop()
			sprite.frame = 0 # the standing frame

	if position != target:
		position = position.move_toward(target, SPEED * delta * (2 if Input.is_action_pressed('sprint') else 1))
		if position == target:
			step_finished.emit()
	else: sprite.stop()
