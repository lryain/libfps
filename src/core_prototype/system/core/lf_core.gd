## Liblast Framework Core - internal class that acts as a starting point and glue between framework components
class_name lfCore
extends Node

const LF_VERSION = {
	&"major" : 0,
	&"minor" : 1,
	&"patch" : 0,
}

@export var lf_components_path = "res://system/core/components/"

@export var lf_component_paths : Array = [
	"lf_commands.gd",
	"lf_cvars.gd",
	"lf_logger.gd",
	"lf_game.gd",
	"lf_server.gd",
	"lf_client.gd",
	"lf_resources.gd",
	"lf_stats.gd",
	"lf_storage.gd",
	"lf_user.gd",
]

const LF_LOG_PREFIX: String = "[color=ffdd44]"
const LF_LOG_ERROR_PREFIX: String = "[color=ff4444]"
const LF_LOG_ERROR_STACK_PREFIX: String = "[color=444444]"

var lf_components : Dictionary


static func lf_log(message):
	print_rich(LF_LOG_PREFIX, message)


static func lf_log_error(message):
	var stack = get_stack()
	stack.remove_at(0) # remove this level
	var stack_str : String = ""
	for i in stack:
		stack_str += "\n%d: %s:%d @ %s" % [stack.find(i), i.source, i.line, i.function]
	print_rich(LF_LOG_ERROR_PREFIX, message, LF_LOG_ERROR_STACK_PREFIX, stack_str)


func _init() -> void:
	lf_log("[b]initializing Liblast Framework Core[/b]")
	
	var lf_ver : String = "%d.%d.%d" % [
			LF_VERSION.major,
			LF_VERSION.minor,
			LF_VERSION.patch,
			]
			
	var game_ver = ProjectSettings.get_setting_with_override("application/config/version")
	var game_name = ProjectSettings.get_setting_with_override("application/config/name")
	
	lf_log("liblast framework v. %s" % [lf_ver])
	
	if game_name:
		lf_log("%s" % [game_name])
	if game_ver:
		lf_log("v. %s" % [game_ver])
	
	lf_log("loading core components...")
	
	var errors : int = 0
	
	for i in lf_component_paths:
		var component = load(lf_components_path.path_join(i)) as Script
		if component:
			var component_name = component.get_global_name()
			lf_log("LOAD\t%s" % [i])
			var node = Node.new()
			node.set_script(component)
			node.name = component_name
			add_child(node)
			lf_components[component_name] = node
		else:
			lf_log_error("FAILED to load component from path %s " % [[i]])
			errors += 1
	
	assert(errors == 0, "%d errors occured while loading core framework components" % [errors])
