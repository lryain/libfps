extends Node3D
class_name Weapon

#@export_category("Base stats")
@export var base_damage: int = 15
@export var rounds_per_minute: int = 500
@export var magazine_size: int = 30
@export var reload_time_seconds: int = 3
@export var bullet_random_spread_degrees: float = 0.1
#@export_category("Recoil")
@export var recoil_amount: float = 1
@export var recoil_pattern = Polygon2D


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func shoot():
	$Muzzle/MuzzleFlash.flash()


func reload():
	pass


func deal_damage():
	pass


func recoil():
	pass

