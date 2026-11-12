class_name TestCase
extends RefCounted
## Base class for headless test suites. Collects failures instead of aborting.

var failures: Array[String] = []
var current_test := ""


## Records a failure when `actual` differs from `expected` (floats compared with tolerance).
func assert_eq(actual, expected, msg := "") -> void:
	var ok: bool
	if typeof(actual) == TYPE_FLOAT or typeof(expected) == TYPE_FLOAT:
		ok = is_equal_approx(float(actual), float(expected)) or absf(float(actual) - float(expected)) < 0.001
	else:
		ok = actual == expected
	if ok: return
	failures.append("%s: expected %s, got %s %s" % [current_test, str(expected), str(actual), msg])


## Records a failure when `cond` is false.
func assert_true(cond: bool, msg := "") -> void:
	if cond: return
	failures.append("%s: assertion failed %s" % [current_test, msg])
