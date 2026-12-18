extends Node

var saved_position = null
var wild_species = 'rattata'
var wild_level = 5

var playerParty = Party.new(
	Database.makePokemon('zekrom'),
	Database.makePokemon('reshiram')
)
