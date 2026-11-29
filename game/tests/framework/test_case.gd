extends RefCounted
## Base class for tests. Extend it via
##   extends "res://tests/framework/test_case.gd"
## and add methods whose name starts with "test_".

var _failures: PackedStringArray = PackedStringArray()
var _assertions: int = 0


func before_each() -> void:
	pass


func after_each() -> void:
	pass


func get_failures() -> PackedStringArray:
	return _failures


func get_assertion_count() -> int:
	return _assertions


func clear_results() -> void:
	_failures = PackedStringArray()
	_assertions = 0


func fail(message: String) -> void:
	_assertions += 1
	_failures.append(message)


func assert_true(condition: bool, message: String = "expected true") -> void:
	_assertions += 1
	if not condition:
		_failures.append(message)


func assert_false(condition: bool, message: String = "expected false") -> void:
	assert_true(not condition, message)


func assert_eq(actual: Variant, expected: Variant, message: String = "") -> void:
	_assertions += 1
	if typeof(actual) != typeof(expected) or actual != expected:
		_failures.append("%s expected <%s> (%s), got <%s> (%s)" % [
			message, str(expected), type_string(typeof(expected)),
			str(actual), type_string(typeof(actual))])


func assert_not_null(value: Variant, message: String = "expected non-null") -> void:
	assert_true(value != null, message)
