extends StaticBody2D


func interact():
	GameState.playerParty.heal()
	print('fully healed')
