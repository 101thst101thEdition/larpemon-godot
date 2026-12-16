class_name Party
extends RefCounted

var members = []
var activeIndex = 0

func _init(creature1:Creature, creature2:Creature = null, creature3:Creature = null, creature4:Creature = null, creature5:Creature = null, creature6:Creature = null):
	for creature in [creature1, creature2, creature3, creature4, creature5, creature6]:
		if creature != null:
			members.append(creature)
func getActive():
	return members[activeIndex]
func hasAliveMembers():
	for creature in members:
		if creature.isAlive(): return true
	return false
func switchTo(index) -> bool:
	if index >= 0 and index < members.size() and members[index].isAlive() and activeIndex != index:
		activeIndex = index
		return true
	return false
func switchToNextAlive() -> bool:
	for i in range(members.size()):
		if switchTo(i):
			return true
	return false
func heal():
	for i in members:
		activeIndex = 0
		i.currentHP = i.realStats['hp']
