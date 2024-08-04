extends CharacterComponent
class_name WeaponsCharacterComponent

@export var weapons: Array[Weapon]

var model_character_component : ModelCharacterComponent
var multiplayer_character_component : MultiplayerCharacterComponent

# Called when the node enters the scene tree for the first time.
func _init() -> void:
	await ready

	var interface = Interface.get_interface(character) as Interface

	for implement in interface.implements:
		if implement is ModelCharacterComponent:
			model_character_component = implement
		elif implement is MultiplayerCharacterComponent:
			multiplayer_character_component = implement


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if weapons.is_empty():
		return

	for w in weapons:
		w.character = character


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action(character.get_action_name(&"weapon_shoot")):
		weapons[0].set_trigger(event.is_pressed())
