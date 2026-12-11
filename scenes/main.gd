extends Node
## Spike: single save slot. Save/Load buttons (or Esc / F9). The secret flag in
## Flags lives outside Dialogic's save, so it should survive loading.

var _status: Label


func _ready() -> void:
	_build_menu()
	Dialogic.start("res://timelines/intro.dtl")


func _build_menu() -> void:
	var layer := CanvasLayer.new()
	layer.layer = 100 # above Dialogic's layout
	add_child(layer)

	var box := HBoxContainer.new()
	box.position = Vector2(16, 16)
	layer.add_child(box)

	var save_btn := Button.new()
	save_btn.text = "Save"
	save_btn.focus_mode = Control.FOCUS_NONE
	save_btn.pressed.connect(_save)
	box.add_child(save_btn)

	var load_btn := Button.new()
	load_btn.text = "Load"
	load_btn.focus_mode = Control.FOCUS_NONE
	load_btn.pressed.connect(_load)
	box.add_child(load_btn)

	if OS.is_debug_build(): # testing aid, absent from exported release builds
		var reset_btn := Button.new()
		reset_btn.text = "Reset flags (debug)"
		reset_btn.focus_mode = Control.FOCUS_NONE
		reset_btn.pressed.connect(func() -> void:
			Flags.reset_all()
			_status.text = "  secret flags cleared")
		box.add_child(reset_btn)

	_status = Label.new()
	box.add_child(_status)


func _save() -> void:
	Dialogic.Save.save("")
	_status.text = "  saved"


func _load() -> void:
	if not Dialogic.Save.has_slot(""):
		_status.text = "  nothing saved yet"
		return
	Dialogic.Save.load("")
	var secret := Flags.has_secret("opened_the_door")
	var candle: Variant = Dialogic.VAR.get_variable("lit_candle")
	_status.text = "  loaded (secret: %s, candle: %s)" % [secret, candle]
	print("[Main] loaded slot: secret opened_the_door=%s, ordinary lit_candle=%s" % [secret, candle])


func _unhandled_key_input(event: InputEvent) -> void:
	if not event.pressed:
		return
	if event.keycode == KEY_ESCAPE:
		_save()
	elif event.keycode == KEY_F9:
		_load()
