extends Area2D

const ENCOUNTER_RATE = 15

func _on_body_entered(body: Node2D) -> void:
	await body.step_finished
	if randi_range(1,256) <= ENCOUNTER_RATE: print('op encounter')
	else:
		print('rustle')
