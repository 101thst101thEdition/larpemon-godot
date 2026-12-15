extends CharacterBody2D

const TILE = 32
const SPEED = 120

var target = Vector2.ZERO
signal step_finished

@onready var sprite = $AnimatedSprite2D

func _ready():
	position = (position / TILE).floor() * TILE + Vector2(TILE / 2, TILE / 2)
	target = position

func _physics_process(delta):
	if position == target:
		var direction = Vector2.ZERO
		if Input.is_action_pressed("move_left"):
			direction = Vector2.LEFT
			sprite.animation = "walk_left"
		elif Input.is_action_pressed("move_right"):
			direction = Vector2.RIGHT
			sprite.animation = "walk_right"
		elif Input.is_action_pressed("move_up"):
			direction = Vector2.UP
			sprite.animation = "walk_up"
		elif Input.is_action_pressed("move_down"):
			direction = Vector2.DOWN
			sprite.animation = "walk_down"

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
