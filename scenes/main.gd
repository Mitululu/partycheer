extends Node
## Spike: single save slot. Save/Load buttons, each also bound to an InputMap action
## (debug_save / debug_load / debug_reset_flags / debug_dump) so keyboard, buttons and
## automated tests all share one code path.
##
## Secret flags live in Flags (separate file, survive Load). Ordinary flags are Dialogic
## variables (inside the save slot, revert on Load).

var _status: Label


func _ready() -> void:
	_build_menu()
	Dialogic.start("res://timelines/intro.dtl")


func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("debug_save"):
		_save()
	elif Input.is_action_just_pressed("debug_load"):
		_load()
	elif Input.is_action_just_pressed("debug_dump"):
		_dump()
	elif OS.is_debug_build() and Input.is_action_just_pressed("debug_reset_flags"):
		_reset_flags()


func _build_menu() -> void:
	var layer := CanvasLayer.new()
	layer.layer = 100 # above Dialogic's layout
	add_child(layer)

	var box := HBoxContainer.new()
	box.position = Vector2(16, 16)
	layer.add_child(box)

	_add_button(box, "Save", _save)
	_add_button(box, "Load", _load)
	if OS.is_debug_build(): # testing aid, absent from exported release builds
		_add_button(box, "Reset flags (debug)", _reset_flags)

	_status = Label.new()
	box.add_child(_status)


func _add_button(parent: Control, text: String, handler: Callable) -> void:
	var button := Button.new()
	button.text = text
	button.focus_mode = Control.FOCUS_NONE
	button.pressed.connect(handler)
	parent.add_child(button)


func _save() -> void:
	Dialogic.Save.save("")
	_status.text = "  saved"


func _load() -> void:
	if not Dialogic.Save.has_slot(""):
		_status.text = "  nothing saved yet"
		print("[Main] load requested, but no save slot exists")
		return
	Dialogic.Save.load("")
	_status.text = "  loaded (%s)" % _flag_summary()
	print("[Main] loaded slot: %s" % _flag_summary())


func _reset_flags() -> void:
	Flags.reset_all()
	_status.text = "  secret flags cleared"


func _dump() -> void:
	print("[Main] state: %s" % _flag_summary())


func _flag_summary() -> String:
	# A slot saved before lit_candle existed has no such variable; don't let that error out.
	var candle: Variant = "<unset>"
	if Dialogic.VAR.has("lit_candle"):
		candle = Dialogic.VAR.get_variable("lit_candle")
	return "secret opened_the_door=%s, ordinary lit_candle=%s" % [
		Flags.has_secret("opened_the_door"), candle]
