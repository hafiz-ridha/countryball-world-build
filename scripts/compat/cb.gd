class_name Cb
extends Reference
## A method to call later, with extra arguments after the caller's own.

var object
var method: String
var binds: Array


func _init(new_object, new_method: String, new_binds: Array = []):
	object = new_object
	method = new_method
	binds = new_binds


func run(arguments: Array = []):
	return object.callv(method, arguments + binds)
