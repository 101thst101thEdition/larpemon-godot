class_name Database
extends RefCounted

static var moveData = JSON.parse_string(FileAccess.get_file_as_string('res://moves.json'))
static var pokeData = JSON.parse_string(FileAccess.get_file_as_string('res://pokemon.json'))

static func makeMove(key):
	return Move.new(moveData[key]['name'],moveData[key]['type'],moveData[key]['power'],moveData[key]['accuracy'],moveData[key]['category'])
static func makePokemon(key, level=10, move1 = null, move2 = null, move3=null, move4=null):
	var d = Creature.new(key, pokeData[key]['name'],pokeData[key]['types'][0],pokeData[key]['hp'],pokeData[key]['attack'],pokeData[key]['defense'],pokeData[key]['specialAttack'],pokeData[key]['specialDefense'],pokeData[key]['speed'],level,pokeData[key]['baseExp'], pokeData[key]['growthRate'], pokeData[key]['types'][1] if pokeData[key]['types'].size()>1 else '')
	d.moveset = []
	for move in pokeData[key]['moves']:
		d.moveset.append(makeMove(move) if move is String else move)
	var g = [move1, move2, move3, move4]
	g = g.filter(func(x):return x!= null)
	if not g.is_empty():
		d.moveset = []
		for c in g:
			d.moveset.append(c)
	d.calculateStats()
	return d
static func makeWild(key, level):
	return makePokemon(key,level, null, null, null, null)
