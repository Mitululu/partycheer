extends Node
## Spike: Esc saves (single slot), F9 loads. The secret flag should persist across load.

func _ready() -> void:
	Dialogic.start("res://timelines/intro.dtl")


func _unhandled_key_input(event: InputEvent) -> void:
	if not event.pressed:
		return
	if event.keycode == KEY_ESCAPE:
		Dialogic.Save.save("")
		print("saved")
	elif event.keycode == KEY_F9:
		Dialogic.Save.load("")
		print("loaded")
