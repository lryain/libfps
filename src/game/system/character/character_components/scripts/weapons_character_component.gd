extends CharacterComponent
class_name WeaponsCharacterComponent

@export var weapons: Array[Weapon]

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action("weapon_shoot") and event.is_pressed():
		weapons[0].shoot()
