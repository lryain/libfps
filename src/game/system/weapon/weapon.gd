extends Node3D
class_name Weapon

var character : Character

var hit_detection_exclude: Array[PhysicsBody3D]

#@export_category("Base stats")
@export var full_auto: bool = true
@export var base_damage: int = 15
@export var rounds_per_minute: int = 500
@export var magazine_size: int = 30
@export var reload_time_seconds: int = 3
@export var bullet_random_spread_degrees: float = 0.1
#@export_category("Recoil")
@export var recoil_amount: float = 1
@export var recoil_pattern = Polygon2D


var trigger: bool = false

var shooting_tween: Tween
var remaining_shots: int

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	remaining_shots = magazine_size


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func set_trigger(pressed:bool):
	if pressed:
		$Muzzle/MuzzleFlash.flash()
		if can_shoot():
			trigger = true
			if full_auto:
				if is_instance_valid(shooting_tween):
					if shooting_tween.is_running():
						return
				else:
					pass
			var hit = shoot()
			print("Shooting: ", hit)
			for i in hit.hits:
				if i is Damagable:
					i.damage(base_damage)
		else:
			reload()
		#if character:
			#var camera = character.camera
	else:
		trigger = false


@export_flags_3d_physics var collision_mask : int = 0xFFFFFFFF

# Returns list of players shot
func cast_ray(from : Vector3, to : Vector3):
	var hits = []
	var ray_targets = []
	assert(hit_detection_exclude.is_empty() == false, "Hit detection exclude array is empty, but the gun is trying to shoot")
	var exclude = [character] + hit_detection_exclude

	var space_state = get_world_3d().direct_space_state
	while true:

		var ray_params = PhysicsRayQueryParameters3D.\
		create(from, to, collision_mask, exclude)

		var ray = space_state.intersect_ray(ray_params)
		ray_targets.append(ray_params.to)

		if ray == {}:
			return  { "hits" : hits, "targets": ray_targets }

		print(ray)

		# Add cube
		var cube_obj = MeshInstance3D.new()

		var mesh = BoxMesh.new()
		cube_obj.mesh = mesh
		mesh.size = Vector3.ONE * 0.1
		get_tree().root.add_child(cube_obj)
		cube_obj.global_position = ray.position

		if ray.collider is Node3D:
			hits.append(ray)
			ray_params.from = ray.position
			exclude.append(ray.collider)
			ray_params.exclude = exclude
		else:
			return  { "hits" : hits, "targets": ray_targets }

		#break


func can_shoot() -> bool:
	return remaining_shots > 0


func shoot() -> Dictionary:
	remaining_shots -= 1

	var ray_spawner = character.camera if character else $Muzzle
	var from = ray_spawner.to_global(Vector3(0.0, 0.0, 0.0))
	var to = ray_spawner.to_global(Vector3(0.0, 0.0, -1000.0))

	var raycast_result = cast_ray(from, to)
	return raycast_result


func reload():
	hide()
	await create_tween().tween_interval(reload_time_seconds).finished
	show()
	remaining_shots = magazine_size
#
#func inflict_damage():
	#pass


func recoil():
	pass

