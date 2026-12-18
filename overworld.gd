extends Node2D

@onready var player = $Player

func _ready() -> void:
	player.step_finished.connect(_on_step_finished)

func _on_step_finished() -> void:
	for layer in get_tree().get_nodes_in_group('grass'):
		if layer.isGrassAt(player.position):
			layer.tryEncounter(player.position)
			return
