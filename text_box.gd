extends CanvasLayer

signal finished
var open = false

@onready var label = $Panel/Label

func _ready():
	hide()

func say(text):
	if typeof(text) == TYPE_ARRAY:
		for line in text:
			label.text = line
			show()
			await get_tree().process_frame
			open = true
			await finished
	elif typeof(text) == TYPE_STRING:
		label.text = text
		show()
		await get_tree().process_frame
		open = true
		await finished
	open = false
	print(open)
	hide()

func _unhandled_input(event):
	if open and event.is_action_pressed("interact"):
		get_viewport().set_input_as_handled()
		finished.emit()
