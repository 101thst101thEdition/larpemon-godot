extends TileMapLayer

const ENCOUNTER_RATE = 15

@export var spawnTable: Dictionary = {'ho_oh': 60, 'lugia': 40}
@export var minLevel = 3
@export var maxLevel = 6

func isGrassAt(worldPos: Vector2) -> bool:
	var cell = local_to_map(to_local(worldPos))
	return get_cell_source_id(cell) != -1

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

func tryEncounter(playerPos: Vector2) -> void:
	if randi_range(1, 256) <= ENCOUNTER_RATE:
		GameState.saved_position = playerPos
		GameState.wild_species = pickSpecies()
		GameState.wild_level = randi_range(minLevel, maxLevel)
		get_tree().change_scene_to_file('res://control.tscn')
