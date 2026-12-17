class_name WeightedRandom
extends RefCounted

var _rng := RandomNumberGenerator.new()

func _init() -> void:
	_rng.randomize()

func pick(table: Dictionary) -> String:
	if table.is_empty():
		return ""
	
	var keys := table.keys()
	var weights := PackedFloat32Array(table.values())
	var idx := _rng.rand_weighted(weights)
	
	return keys[idx]
