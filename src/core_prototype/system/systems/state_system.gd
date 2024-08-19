extends Node

var world_state : Dictionary = {
	"tick" : 0,
	"entity_states" : {},
}

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	#print("StateComponents in the scene: ", get_tree().get_nodes_in_group("state_component").size())
	pass



func _on_store_button_pressed() -> void:
	await get_tree().physics_frame
	world_state.tick = Engine.get_physics_frames()
	for i in get_tree().get_nodes_in_group("state_component"):
		world_state["entity_states"][i.get_path()] = i.get_state_packed()
	
	print("The world state is %d bytes in size." % [var_to_bytes(world_state).size()])


func _on_restore_button_pressed() -> void:
	print("Restorting world state!")
	
	var j = 4
	while j > 0:
		await get_tree().physics_frame
		for i in world_state["entity_states"].keys():
			get_tree().root.get_node(i).set_state_packed(world_state["entity_states"][i])
		j -= 1
