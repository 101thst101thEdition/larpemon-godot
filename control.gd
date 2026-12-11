extends Control

var bolt_strike = Database.makeMove('bolt_strike')
var sacred_fire = Database.makeMove('sacred_fire')

var zekrom = Database.makePokemon('zekrom', sacred_fire, bolt_strike)
var reshiram = Database.makePokemon('reshiram')
var ho_oh = Database.makePokemon('ho_oh')
var lugia = Database.makePokemon('lugia')

var playerParty = Party.new(zekrom, reshiram)
var enemyParty = Party.new(ho_oh, lugia)

@onready var buttons = [$Button, $Button2, $Button3, $Button4]



# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	$Label.text = str(enemyParty.getActive().name+': ' + str(enemyParty.getActive().currentHP)+"/"+str(enemyParty.getActive().HP))
	$Label2.text = str(playerParty.getActive().name+': ' + str(playerParty.getActive().currentHP)+"/"+str(playerParty.getActive().HP))
	for button in range(buttons.size()):
		var moveEquivalent = playerParty.getActive().moveset[button] if playerParty.getActive().moveset.size() > button else null
		if moveEquivalent != null:
			buttons[button].text = playerParty.getActive().moveset[button].name
			buttons[button].pressed.connect(_on_move_selection.bind(playerParty.getActive().moveset[button]))
		else:
			buttons[button].hide()

func _on_move_selection(move: Move) -> void:
	if playerParty.getActive().isAlive() and enemyParty.getActive().isAlive():
		playRound(playerParty.getActive(), enemyParty.getActive(), move, enemyParty.getActive().moveset.pick_random())
	$Label.text = str(enemyParty.getActive().name+': ' + str(enemyParty.getActive().currentHP)+"/"+str(enemyParty.getActive().HP))
	$Label2.text = str(playerParty.getActive().name+': ' + str(playerParty.getActive().currentHP)+"/"+str(playerParty.getActive().HP))
func refreshMoveButtons():
	for button in range(buttons.size()):
		buttons[button].show()
		var moveEquivalent = playerParty.getActive().moveset[button] if playerParty.getActive().moveset.size() > button else null
		if moveEquivalent != null:
			buttons[button].text = playerParty.getActive().moveset[button].name
			buttons[button].pressed.connect(_on_move_selection.bind(playerParty.getActive().moveset[button]))
		else:
			buttons[button].hide()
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
			logMessage(attacker.name+' missed with '+moveUsed.name+'!')
			return
		logMessage(attacker.name +' uses '+moveUsed.name)
		if typeMultiplier == 0: 
			logMessage('It has no effect...')
			return
		if critical == 1.5: logMessage('Critical hit!')
		if typeMultiplier == 0.25: logMessage("It's mostly ineffective...")
		if typeMultiplier == 0.5: logMessage("It's not very effective...")
		if typeMultiplier == 2.0: logMessage("It's super effective!")
		if typeMultiplier == 4.0: logMessage("It's extremely effective!")
		defender.takeDamage(damageDealt)
		if defender.currentHP <= 0:
			logMessage(defender.name+' has been knocked out!')
	else: return damageDealt
func logMessage(text:String):
	$RichTextLabel.append_text(text + '\n')
