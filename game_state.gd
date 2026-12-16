extends Node

var saved_position = null

var playerParty = Party.new(
	Database.makePokemon('zekrom', Database.makeMove('sacred_fire'), Database.makeMove('bolt_strike')),
	Database.makePokemon('reshiram')
)
