class_name Creature
extends RefCounted

var name: String
var type: String
var type2: String
var HP: int
var currentHP: int
var attack:int
var defense:int
var specialAttack:int
var specialDefense:int
var speed:int

func _init(p_name: String,p_type:String, p_hp:int, p_attack:int, p_defense:int, p_specialAttack:int, p_specialDefense:int, p_speed:int, p_type2 = '')-> void:
	name = p_name
	type = p_type
	type2 = p_type2
	HP = p_hp
	currentHP = HP
	attack =  p_attack
	defense = p_defense
	specialAttack = p_specialAttack
	specialDefense = p_specialDefense
	speed = p_speed

func takeDamage(damageAmount:int):
	currentHP -= damageAmount
	print(damageAmount)
	if currentHP < 0:
		currentHP = 0
func isAlive() -> bool:
	return currentHP > 0
