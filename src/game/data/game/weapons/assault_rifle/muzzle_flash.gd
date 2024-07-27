extends Node3D

var instances: Array[MeshInstance3D]

var tween: Tween

@export var duration: float = 0.1

var animation_progress: float = 0:
	set(value):
		animation_progress = value
		for i in instances:
			i.set_instance_shader_parameter(&"animation_progress", value)

# Called when the node enters the scene tree for the first time.

## Scan the tree under this node to find all mesh instances and add them to the list
func find_meshes(parent: Node):
	for i in parent.get_children():
		if i is MeshInstance3D:
			instances.append(i)
			if i.get_child_count() > 0:
				find_meshes(i)


func _ready() -> void:
	find_meshes(self)
	animation_progress = 0 # ensure nothing is on
	hide()


func flash():
	if is_instance_valid(tween):
		if tween.is_running():
			tween.kill()

	tween = create_tween()
	show() # show the muzzle flash meshes to play the animation
	tween.tween_property(self, "animation_progress", 1, duration).from(0)
	tween.chain()
	tween.tween_property(self, "visible", false, 0) # hide the muzzle flash as soo nas the animation is over
	tween.play()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
