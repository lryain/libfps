extends MeshInstance3D


# Called when the node enters the scene tree for the first time.
func _ready():
	pass


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	rotate_y(delta * 3.0)



func _on_damagable_cube_damaged(damage_hp):
	print("DAMAGED")
	hide()
