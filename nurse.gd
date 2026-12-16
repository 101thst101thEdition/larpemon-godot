extends StaticBody2D
var lines = ['Hello!', 'Welcome to the Pokemon Center!', 'I will temporarily take your pokemon to heal them.', 'Here they are! Healthy and ready to go.']

func interact():
	GameState.playerParty.heal()
	await Textbox.say(lines)
