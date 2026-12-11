class_name Move
extends RefCounted

var moveName:String
var type:String
var power:int
var accuracy:int
var category:String
var secondaryEffect
var secondaryEffectTarget:String
var secondaryEffectStatChanges:Array
var secondaryEffectChance:int

func _init(p_moveName:String,p_type:String,p_power:int, p_accuracy:int, p_category:String, p_secondaryEffect = null, p_secondaryEffectTarget = '', p_secondaryEffectStatChanges = [0,0,0,0,0], p_secondaryEffectChance = 0):
	moveName = p_moveName
	type = p_type
	power = p_power
	accuracy = p_accuracy
	category = p_category
	secondaryEffect = p_secondaryEffect
	secondaryEffectTarget = p_secondaryEffectTarget
	secondaryEffectStatChanges = p_secondaryEffectStatChanges
	secondaryEffectChance = p_secondaryEffectChance
