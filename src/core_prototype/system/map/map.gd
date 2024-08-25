extends Node3D
class_name Map

@export var content_uuid : PackedByteArray
@export var metadata : ContentMetadata

#func _ready():
	#metadata.map_hash = hash(self)
  
