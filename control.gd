extends Control

const TYPE_COLORS = {
	'normal': '#a8a77a', 'fire': '#ee8130', 'water': '#6390f0', 'electric': '#f7d02c',
	'grass': '#7ac74c', 'ice': '#96d9d6', 'fighting': '#c22e28', 'poison': '#a33ea1',
	'ground': '#e2bf65', 'flying': '#a98ff3', 'psychic': '#f95587', 'bug': '#a6b91a',
	'rock': '#b6a136', 'ghost': '#735797', 'dragon': '#6f35fc', 'dark': '#705746',
	'steel': '#b7b7ce', 'fairy': '#d685ad',
}

var bolt_strike = Database.makeMove('bolt_strike')
var sacred_fire = Database.makeMove('sacred_fire')

var playerParty = GameState.playerParty
var enemyParty = Party.new(Database.makeWild(GameState.wild_species,GameState.wild_level))

@onready var buttons = %MoveGrid.get_children()


func _ready() -> void:
	for creature in playerParty.members:
		$SwitchMenu.add_item(creature.name)
	$SwitchMenu.item_selected.connect(_on_switch_selected)
	for i in range(buttons.size()):
		buttons[i].pressed.connect(_on_move_selection.bind(i))
	for panel in [$EnemyPanel, $PlayerPanel, $BottomBar/LogPanel, $BottomBar/MovePanel]:
		stylePanel(panel)
	refreshMoveButtons()
	refreshSwitchMenu()
	updateLabels()

# UI helper

func makeBox(color: Color, radius: int = 8) -> StyleBoxFlat:
	var box = StyleBoxFlat.new()
	box.bg_color = color
	box.set_corner_radius_all(radius)
	box.set_content_margin_all(10)
	return box

func stylePanel(panel: Control) -> void:
	var box = makeBox(Color(0.1, 0.12, 0.18, 0.9), 10)
	box.set_border_width_all(2)
	box.border_color = Color(1, 1, 1, 0.25)
	panel.add_theme_stylebox_override('panel', box)

func styleMoveButton(button: Button, moveType: String) -> void:
	var color = Color(TYPE_COLORS.get(moveType, '#a8a77a'))
	button.add_theme_stylebox_override('normal', makeBox(color))
	button.add_theme_stylebox_override('hover', makeBox(color.lightened(0.2)))
	button.add_theme_stylebox_override('pressed', makeBox(color.darkened(0.25)))
	button.add_theme_color_override('font_color', Color.WHITE)
	button.add_theme_color_override('font_hover_color', Color.WHITE)
	button.add_theme_color_override('font_pressed_color', Color.WHITE)
	button.add_theme_color_override('font_outline_color', Color(0, 0, 0, 0.6))
	button.add_theme_constant_override('outline_size', 4)

func hpColor(ratio: float) -> Color:
	if ratio > 0.5: return Color('4caf50')
	if ratio > 0.2: return Color('f2c230')
	return Color('e0443e')

func updateBar(bar: ProgressBar, creature) -> void:
	bar.max_value = creature.realStats['hp']
	bar.add_theme_stylebox_override('background', makeBox(Color(0, 0, 0, 0.5), 4))
	bar.add_theme_stylebox_override('fill', makeBox(hpColor(float(creature.currentHP) / creature.realStats['hp']), 4))
	if bar.has_meta('tween'):
		var oldTween = bar.get_meta('tween', null)
		if oldTween != null: oldTween.kill()
		if bar.has_meta('shownCreature'):
			if bar.get_meta('shownCreature', null) != creature:
				bar.value = creature.currentHP
				bar.set_meta('shownCreature', creature)
	else:
		var tween = create_tween()
		tween.tween_property(bar, 'value', creature.currentHP, 0.4)
		bar.set_meta('tween', tween)

func updateXPBar(bar: ProgressBar, creature) -> void:
	bar.min_value = creature.calculateLevel(creature.level)
	bar.max_value = creature.calculateLevel(creature.level + 1)
	bar.value = creature.currentExperience
	bar.add_theme_stylebox_override('background', makeBox(Color(0, 0, 0, 0.5), 3))
	bar.add_theme_stylebox_override('fill', makeBox(Color('4aa3ff'), 3))

# UI

func refreshSwitchMenu():
	for i in range(playerParty.members.size()):
		var cantPick = i == playerParty.activeIndex or not playerParty.members[i].isAlive()
		$SwitchMenu.set_item_disabled(i, cantPick)
	$SwitchMenu.select(playerParty.activeIndex)

func refreshMoveButtons():
	var moves = playerParty.getActive().moveset
	for i in range(buttons.size()):
		if i < moves.size():
			buttons[i].show()
			buttons[i].text = moves[i].name + '\n' + moves[i].type.capitalize() + '  |  PWR ' + str(moves[i].power)
			styleMoveButton(buttons[i], moves[i].type)
		else:
			buttons[i].hide()

func updateLabels():
	var enemy = enemyParty.getActive()
	var player = playerParty.getActive()
	%EnemyName.text = enemy.name + '   Lv ' + str(enemy.level)
	%PlayerName.text = player.name + '   Lv ' + str(player.level)
	%PlayerHPText.text = str(player.currentHP) + ' / ' + str(player.realStats['hp'])
	$EnemyPokesprite.sprite_frames = load("res://assets/pokemon/"+enemy.filePath+'/front.gif')
	$EnemyPokesprite.play()
	$PlayerPokesprite.sprite_frames = load('res://assets/pokemon/'+player.filePath+'/back.gif')
	$PlayerPokesprite.play()
	updateBar(%EnemyHP, enemy)
	updateBar(%PlayerHP, player)
	updateXPBar(%PlayerXP, player)
	

func logMessage(text: String):
	%Log.append_text(text + '\n')

# Battler go go gadget

func _on_move_selection(index: int) -> void:
	if playerParty.getActive().isAlive() and enemyParty.getActive().isAlive():
		playRound(playerParty.getActive(), enemyParty.getActive(), playerParty.getActive().moveset[index], enemyParty.getActive().moveset.pick_random())
	handleFaints()
	%Log.append_text('\n')

func playRound(creature1, creature2, move1, move2):
	var first
	var second
	var firstMove
	var secondMove
	if creature1.realStats['speed'] > creature2.realStats['speed'] or (creature1.realStats['speed'] == creature2.realStats['speed'] and randi_range(1,2) == 1):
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
		damageDealt = ((((2 *attacker.level / 5 + 2)*moveUsed.power*attacker.realStats['attack']/defender.realStats['defense'])/50)+2)*stab
		return mixedDamageCalculation(attacker, defender, moveUsed, damageDealt, runDamage)
	elif moveUsed.category == 'special':
		damageDealt = ((((2 * attacker.level / 5 + 2)*moveUsed.power*attacker.realStats['specialAttack']/defender.realStats['specialDefense'])/50)+2)*stab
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

func _on_switch_selected(index: int) -> void:
	if not playerParty.switchTo(index):
		return
	refreshMoveButtons()
	var enemy = enemyParty.getActive()
	damageCalculation(enemy, playerParty.getActive(), enemy.moveset.pick_random())
	handleFaints()
	refreshSwitchMenu()

func handleFaints():
	if not enemyParty.getActive().isAlive():
		var tempLevel = playerParty.getActive().level
		playerParty.getActive().calculateExperience(enemyParty.getActive())
		if tempLevel != playerParty.getActive().level: logMessage(playerParty.getActive().name+' grew to level '+str(playerParty.getActive().level)+'!')
		if enemyParty.switchToNextAlive():
			logMessage('Enemy sent out ' + enemyParty.getActive().name + '!')
		else:
			endBattle("You win!")
	if not playerParty.getActive().isAlive():
		if playerParty.switchToNextAlive():
			logMessage('Go, ' + playerParty.getActive().name + '!')
			refreshMoveButtons()
		else:
			endBattle("You lose!")

	updateLabels()
	refreshSwitchMenu()

func endBattle(message: String):
	get_tree().change_scene_to_file("res://overworld.tscn")
