extends Node
## Secret flags that survive loading any save. Stored apart from Dialogic's
## per-save state and written to disk the moment a flag changes.

const DEFAULT_PATH := "user://persistent.cfg"
const SECTION := "flags"

## Tests point this at a throwaway file via use_path() so they never touch real flags.
var path := DEFAULT_PATH

var _cfg := ConfigFile.new()


func _ready() -> void:
	use_path(DEFAULT_PATH)


## Switch the backing file and (re)load it from disk. A missing file is fine.
func use_path(new_path: String) -> void:
	path = new_path
	_cfg = ConfigFile.new()
	_cfg.load(path)


func set_secret(flag: String, value: Variant = true) -> void:
	_cfg.set_value(SECTION, flag, value)
	_cfg.save(path)
	print("[Flags] set secret '%s' = %s (written to %s)" % [flag, value, path])


## Testing only: wipe every secret flag, in memory and on disk.
func reset_all() -> void:
	_cfg.clear()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	print("[Flags] reset: all secret flags cleared")


func has_secret(flag: String) -> bool:
	return bool(_cfg.get_value(SECTION, flag, false))


func get_secret(flag: String, default: Variant = null) -> Variant:
	return _cfg.get_value(SECTION, flag, default)
