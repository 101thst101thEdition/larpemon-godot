extends Control
var zekrom := Creature.new('Zekrom', 'electric',100, 150, 120, 120, 100, 90, 'dragon')
var ho_oh := Creature.new('Ho-Oh', 'fire',106, 130, 90, 110, 154, 90, 'flying')
var thunderbolt := Move.new('Thunderbolt','electric',80,100,'special')
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	$Label.text = str(ho_oh.currentHP)

func _on_button_pressed() -> void:
	damageCalculation(zekrom, ho_oh, thunderbolt)
	$Label.text = str(ho_oh.currentHP)
func damageCalculation(attacker, defender, moveUsed):
	var damageDealt:float
	var stab:float
	if attacker.type == moveUsed.type or attacker.type2 == moveUsed.type:
		stab = 1.5
	else: 
		stab = 1
	if moveUsed.category == 'physical':
		damageDealt = (((22*moveUsed.power*attacker.attack/defender.defense)/50)+2)*stab
		mixedDamageCalculation(attacker, defender, moveUsed, damageDealt)
	elif moveUsed.category == 'special':
		damageDealt = (((22*moveUsed.power*attacker.specialAttack/defender.specialDefense)/50)+2)*stab
		mixedDamageCalculation(attacker, defender, moveUsed, damageDealt)
	elif moveUsed.category == 'status':
		pass
func mixedDamageCalculation(_attacker, defender, moveUsed, damageDealt):
	var typeMultiplier = TypeChart.getMultiplier(moveUsed.type, defender.type, defender.type2)
	var critical = 1.5 if randi_range(1,16) == 4 else 1.0
	var roll = randf_range(0.85,1)
	damageDealt = floor(damageDealt*typeMultiplier*critical*roll)
	if randi_range(1,100) >moveUsed.accuracy:
		return
	else:
		if critical == 1.5: print('Critical hit!')
		defender.takeDamage(damageDealt)
