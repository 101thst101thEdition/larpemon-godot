class_name Creature
extends RefCounted

var filePath: String
var name: String
var type: String
var type2: String
var currentHP: int
var moveset = []
var baseStats = {}
var level:int
var realStats = {}
var baseExperience: int
var growthRate: String
var currentExperience: int

func _init(p_filePath:String, p_name: String,p_type:String, p_hp:int, p_attack:int, p_defense:int, p_specialAttack:int, p_specialDefense:int, p_speed:int, p_level: int, p_baseExperience:int,p_growthRate: String, p_type2 = '')-> void:
	filePath = p_filePath
	name = p_name
	type = p_type
	type2 = p_type2
	level = p_level
	baseExperience = p_baseExperience
	growthRate = p_growthRate
	currentExperience = calculateLevel(level)
	baseStats = {'hp' = p_hp, 'attack' =  p_attack, 'defense' = p_defense, 'specialAttack' = p_specialAttack, 'specialDefense' = p_specialDefense, 'speed' = p_speed}
	calculateStats()
	currentHP = realStats['hp']
func takeDamage(damageAmount:int):
	currentHP -= damageAmount
	if currentHP < 0:
		currentHP = 0
func isAlive() -> bool:
	return currentHP > 0
func calculateStats():
	for stat in baseStats:
		if stat == 'hp':
			var temphp = floor(2 * baseStats['hp'] * level/100) + level + 10
			realStats.set('hp', temphp)
		else:
			realStats.set(stat, floor(2 * baseStats[stat] * level / 100) + 5)
func calculateLevel(newLevel):
	if growthRate == 'fast': return int(4 * pow(newLevel, 3) / 5)
	if growthRate == 'medium-fast': return int(pow(newLevel, 3))
	if growthRate == 'slow': return int(5 * pow(newLevel, 3) / 4)
	if growthRate == 'medium-slow': return int ((6 * pow(newLevel, 3) / 5) - (15 * pow(newLevel, 2)) + (100 * newLevel) - 140)
	return int(pow(newLevel, 3))
func calculateExperience(enemy):
	currentExperience += floor(enemy.baseExperience * enemy.level/7)
	var oldHP = realStats['hp']
	var oldLevel = level
	while currentExperience >= calculateLevel(level+1) and level < 100:
		level+=1
	calculateStats()
	if level != oldLevel:
		currentHP += realStats['hp']-oldHP
	
