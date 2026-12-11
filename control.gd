extends Control
var zekrom := Creature.new('Zekrom', 'electric',100, 150, 120, 120, 100, 90, 'dragon')
var ho_oh := Creature.new('Ho-Oh', 'fire',106, 130, 90, 110, 154, 90, 'flying')
var thunderbolt := Move.new('Thunderbolt','electric',80,100,'special')
var sacred_fire := Move.new('Sacred Fire', 'fire', 100, 95, 'physical')
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	$Label.text = str("Ho-Oh: " + str(ho_oh.currentHP)+"/"+str(ho_oh.HP))
	$Label2.text = str("Zekrom: " + str(zekrom.currentHP)+"/"+str(zekrom.HP))

func _on_button_pressed() -> void:
	if zekrom.isAlive() and ho_oh.isAlive():
		playRound(zekrom, ho_oh, thunderbolt, sacred_fire)
	$Label.text = str("Ho-Oh: " + str(ho_oh.currentHP)+"/"+str(ho_oh.HP))
	$Label2.text = str("Zekrom: " + str(zekrom.currentHP)+"/"+str(zekrom.HP))
	
func playRound(creature1, creature2, move1, move2):
	var first
	var second
	var firstMove
	var secondMove
	if creature1.speed > creature2.speed or (creature1.speed == creature2.speed and randi_range(1,2) == 1):
		first = creature1
		second = creature2
		firstMove = move1
		secondMove = move2
	else:
		first = creature2
		second = creature1
		firstMove = move2
		secondMove = move1
	damageCalculation(first, second, firstMove)
	if second.isAlive(): damageCalculation(second, first, secondMove)
func damageCalculation(attacker, defender, moveUsed, runDamage=true):
	var damageDealt:float
	var stab:float
	if attacker.type == moveUsed.type or attacker.type2 == moveUsed.type:
		stab = 1.5
	else: 
		stab = 1
	if moveUsed.category == 'physical':
		damageDealt = (((22*moveUsed.power*attacker.attack/defender.defense)/50)+2)*stab
		return mixedDamageCalculation(attacker, defender, moveUsed, damageDealt, runDamage)
	elif moveUsed.category == 'special':
		damageDealt = (((22*moveUsed.power*attacker.specialAttack/defender.specialDefense)/50)+2)*stab
		return mixedDamageCalculation(attacker, defender, moveUsed, damageDealt, runDamage)
	elif moveUsed.category == 'status':
		pass
func mixedDamageCalculation(attacker, defender, moveUsed, damageDealt, runDamage):
	var typeMultiplier = TypeChart.getMultiplier(moveUsed.type, defender.type, defender.type2)
	var critical = 1.0 if randi_range(1,16) != 4  or runDamage == false else 1.5
	var roll = randf_range(0.85,1) if runDamage == true else 1.0
	damageDealt = floor(damageDealt*typeMultiplier*critical*roll)
	if runDamage == true:
		if randi_range(1,100) >moveUsed.accuracy:
			print('It missed!')
			return
		if critical == 1.5: print('Critical hit!')
		print(attacker.name +' uses '+moveUsed.name)
		defender.takeDamage(damageDealt)
	else: return damageDealt
