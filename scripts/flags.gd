extends Node
## Secret flags that survive loading any save. Stored apart from Dialogic's
## per-save state and written to disk the moment a flag changes.

const PATH := "user://persistent.cfg"
const SECTION := "flags"

var _cfg := ConfigFile.new()


func _ready() -> void:
	_cfg.load(PATH) # missing file on first run is fine


func set_secret(flag: String, value: Variant = true) -> void:
	_cfg.set_value(SECTION, flag, value)
	_cfg.save(PATH)
	print("[Flags] set secret '%s' = %s (written to %s)" % [flag, value, PATH])


## Testing only: wipe every secret flag, in memory and on disk.
func reset_all() -> void:
	_cfg.clear()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(PATH))
	print("[Flags] reset: all secret flags cleared")


func has_secret(flag: String) -> bool:
	return bool(_cfg.get_value(SECTION, flag, false))


func get_secret(flag: String, default: Variant = null) -> Variant:
	return _cfg.get_value(SECTION, flag, default)
