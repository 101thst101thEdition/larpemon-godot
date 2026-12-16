extends Area2D

const ENCOUNTER_RATE = 15

func _on_body_entered(body: Node2D) -> void:
	await body.step_finished
	if randi_range(1,256) <= ENCOUNTER_RATE: 
		GameState.saved_position = body.position
		get_tree().change_scene_to_file('res://control.tscn')
	else:
		print('rustle')
