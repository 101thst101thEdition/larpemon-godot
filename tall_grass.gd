extends Area2D

const ENCOUNTER_RATE = 15

@export var spawnTable: Dictionary = {'ho_oh': 35, 'lugia': 5}
@export var minLevel = 2
@export var maxLevel = 5

func pickSpecies() -> String:
	var total = 0
	for weight in spawnTable.values():
		total += weight
	var roll = randi_range(1, total)
	for species in spawnTable:
		roll -= spawnTable[species]
		if roll <= 0:
			return species
	return spawnTable.keys()[0]

func _on_body_entered(body: Node2D) -> void:
	await body.step_finished
	if randi_range(1,256) <= ENCOUNTER_RATE:
		GameState.saved_position = body.position
		GameState.wild_species = pickSpecies()
		GameState.wild_level = randi_range(minLevel, maxLevel)
		get_tree().change_scene_to_file('res://control.tscn')
