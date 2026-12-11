extends SceneTree
## Headless regression tests for the flag mechanics. Run with tests/run.sh.
##
## Uses a throwaway flag file and a throwaway Dialogic save slot, so it never touches
## your real flags or saves.

const TEST_FLAG_FILE := "user://test_persistent.cfg"
const TEST_SLOT := "test_slot"
const DOOR := "opened_the_door"
const CANDLE := "lit_candle"

var _passed := 0
var _failed := 0
var _flags: Node
var _dialogic: Node


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	_flags = root.get_node("Flags")
	_dialogic = root.get_node("Dialogic")
	_cleanup()
	_flags.use_path(TEST_FLAG_FILE)

	_test_flag_starts_unset()
	_test_secret_flag_is_written_immediately()
	_test_secret_flag_survives_loading_an_older_save()
	_test_ordinary_flag_reverts_on_load()
	_test_load_without_slot()
	await _test_timeline_events_set_both_flags()
	_test_reset_clears_flags()

	_cleanup()
	print("")
	if _failed == 0:
		print("ALL TESTS PASSED (%d checks)" % _passed)
	else:
		print("TESTS FAILED (%d failed, %d passed)" % [_failed, _passed])
	# Exit hard: Godot 4.7 + Dialogic can crash during normal shutdown after a timeline ran.
	# The pass/fail marker above is what tests/run.sh reads, not the exit code.
	OS.kill(OS.get_process_id())


func _check(condition: bool, name: String) -> void:
	if condition:
		_passed += 1
		print("  ok    %s" % name)
	else:
		_failed += 1
		print("  FAIL  %s" % name)


func _fresh() -> void:
	_flags.reset_all()
	_dialogic.clear()
	_dialogic.VAR.set_variable(CANDLE, false)


func _candle() -> Variant:
	return _dialogic.VAR.get_variable(CANDLE)


func _save_test_slot() -> void:
	_dialogic.Save.save(TEST_SLOT, false, _dialogic.Save.ThumbnailMode.NONE)


func _test_flag_starts_unset() -> void:
	print("flags start unset")
	_fresh()
	_check(not _flags.has_secret(DOOR), "secret flag is false after reset")
	_check(_candle() == false, "ordinary flag is false after reset")


func _test_secret_flag_is_written_immediately() -> void:
	print("secret flag is written to disk immediately")
	_fresh()
	_flags.set_secret(DOOR)
	_check(FileAccess.file_exists(TEST_FLAG_FILE), "flag file exists right after set (no save needed)")
	_flags.use_path(TEST_FLAG_FILE) # simulates a game restart: reload from disk
	_check(_flags.has_secret(DOOR), "secret flag is still true after reloading from disk")


func _test_secret_flag_survives_loading_an_older_save() -> void:
	print("secret flag survives loading an older save")
	_fresh()
	_save_test_slot() # saved BEFORE the door is opened
	_flags.set_secret(DOOR)
	_dialogic.Save.load(TEST_SLOT)
	_check(_flags.has_secret(DOOR), "secret flag still true after Load")
	_flags.use_path(TEST_FLAG_FILE)
	_check(_flags.has_secret(DOOR), "secret flag still true on disk after Load")


func _test_ordinary_flag_reverts_on_load() -> void:
	print("ordinary (Dialogic) flag reverts on load")
	_fresh()
	_save_test_slot() # candle unlit at save time
	_dialogic.VAR.set_variable(CANDLE, true)
	_check(_candle() == true, "candle is lit before Load")
	_dialogic.Save.load(TEST_SLOT)
	_check(_candle() == false, "candle reverts to unlit after Load")


func _test_load_without_slot() -> void:
	print("load with no save slot")
	if _dialogic.Save.has_slot(TEST_SLOT):
		_dialogic.Save.delete_slot(TEST_SLOT)
	_check(not _dialogic.Save.has_slot(TEST_SLOT), "has_slot is false when nothing is saved")


func _test_timeline_events_set_both_flags() -> void:
	print("timeline events set both flags")
	_fresh()
	_dialogic.start_timeline("res://tests/events.dtl")
	var timer := create_timer(5.0)
	timer.timeout.connect(func() -> void: _dialogic.timeline_ended.emit())
	await _dialogic.timeline_ended
	_check(_flags.has_secret(DOOR), "'do Flags.set_secret(...)' set the secret flag")
	_check(_candle() == true, "'set {lit_candle} = true' set the ordinary flag")


func _test_reset_clears_flags() -> void:
	print("reset clears flags")
	_flags.set_secret(DOOR)
	_flags.reset_all()
	_check(not _flags.has_secret(DOOR), "flag cleared in memory")
	_check(not FileAccess.file_exists(TEST_FLAG_FILE), "flag file deleted")


func _cleanup() -> void:
	if _dialogic.Save.has_slot(TEST_SLOT):
		_dialogic.Save.delete_slot(TEST_SLOT)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_FLAG_FILE))
