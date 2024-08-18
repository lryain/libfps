class_name Entity
extends Node3D

@export var is_static : bool = false
@export var is_networked : bool = true
#@export_category("Networking")
#@export_range(0, ) var networking_priority : float

## current state of the WorldObject
var _state : Dictionary


## State Definition describes what fields does the state dictionary contain, and maps node properties to them
@export var state_definition : Dictionary = {
	"pos" : &"position",
	"rot" : &"rotation",
	"scl" : &"scale",
}


func _get_state() -> Dictionary:
	for i in state_definition.keys():
		_state[i] = get(state_definition[i] as StringName)
	return _state


func _set_state(state: Dictionary):
	for i in state.keys():
		_state[i] = state[i]


func _process_tick():
	pass
