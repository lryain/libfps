## Abstract class for a Liblast Framework Core Component
class_name lfCoreComponent
extends Node

var lf_core_components : Dictionary


func _init():
	lfCore.lf_log("INIT\t%s" % [self.get_script().get_global_name()])


func _ready() -> void:
	lfCore.lf_log("READY\t%s" % [self.get_script().get_global_name()])
