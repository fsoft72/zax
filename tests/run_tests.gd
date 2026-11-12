extends SceneTree
## Headless test runner: loads every tests/test_*.gd suite and runs its test_* methods.
## Usage: godot --headless --path . -s tests/run_tests.gd

const TESTS_DIR := "res://tests/"


## Entry point: runs all suites and quits with exit code 0 (pass) or 1 (fail).
func _initialize() -> void:
	var total := 0
	var failed: Array[String] = []
	var files := DirAccess.get_files_at(TESTS_DIR)
	for file in files:
		if not file.begins_with("test_") or not file.ends_with(".gd"): continue
		if file == "test_case.gd": continue
		var script: GDScript = load(TESTS_DIR + file)
		if script == null or not script.can_instantiate():
			failed.append("%s: failed to load" % file)
			continue
		var suite = script.new()
		for method in script.get_script_method_list():
			var name: String = method["name"]
			if not name.begins_with("test_"): continue
			total += 1
			suite.current_test = "%s::%s" % [file, name]
			suite.call(name)
		failed.append_array(suite.failures)
	for f in failed:
		printerr("FAIL ", f)
	print("Tests run: %d, failures: %d" % [total, failed.size()])
	quit(1 if failed.size() > 0 else 0)
