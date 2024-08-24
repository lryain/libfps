## Liblast Framework Core - internal class that acts as a starting point and glue between framework components
class_name lfCore
extends Node

const LF_VERSION = {
	&"major" : 0,
	&"minor" : 1,
	&"patch" : 0,
}

const LF_COMPONENT_PATHS : Dictionary = {
	&"lfCommands" : "res://system/core/components/lf_commands.gd",
	&"lfCVars" : "res://system/core/components/lf_cvars.gd",
	&"lfLogger" : "res://system/core/components/lf_logger.gd",
	&"lfGame" : "res://system/core/components/lf_game.gd",
	&"lfServer" : "res://system/core/components/lf_server.gd",
	&"lfClient" : "res://system/core/components/lf_client.gd",
	&"lfResources" : "res://system/core/components/lf_resources.gd",
	&"lfStats" : "res://system/core/components/lf_stats.gd",
	&"lfStorage" : "res://system/core/components/lf_storage.gd",
	&"lfUser" : "res://system/core/components/lf_user.gd",
}

const LF_LOG_PREFIX: String = "[color=ffdd44]"
const LF_LOG_ERROR_PREFIX: String = "[color=ff4444]"
const LF_LOG_ERROR_STACK_PREFIX: String = "[color=444444]"

var lf_components : Dictionary


static func lf_log(message):
	print_rich(LF_LOG_PREFIX, message)


static func lf_log_error(message):
	var stack = get_stack()
	stack.remove_at(0) # remove this level
	var stack_str : String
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
	
	lf_log("framework v.%s" % [lf_ver])
	if not game_ver.is_empty():
		lf_log("game v.%s" % [game_ver])
	
	lf_log("loading core components...")
	
	var errors : int = 0
	
	for i in LF_COMPONENT_PATHS.keys():
		#lf_log(i)
		var component = load(LF_COMPONENT_PATHS[i])
		if component:
			lf_components[i] = component
			lf_log("LOAD\t%s" % [i])
			var node = Node.new()
			node.set_script(component)
			node.name = i
			add_child(node)
		else:
			lf_log_error("FAILED to load %s component from path %s " % [i, LF_COMPONENT_PATHS[i]])
			errors += 1
	
	assert(errors == 0, "%d errors occured while loading core framework components" % [errors])
