extends Node

## Liblast Logger

var _multiplayer : MultiplayerAPI

var line_marker : String = '»'

func _get_color_from_pid(pid : int) -> Color:
	var color : Color
	var hue = fmod(float(pid) / 10000.0, 0.3)
	color = Color.from_ok_hsl(hue + 0.2, 1, 0.85)
	return color


func set_multiplayer(new_multiplayer: MultiplayerAPI):
	_multiplayer = new_multiplayer


func log(what : Variant) -> void:
	var pid : int

	if is_instance_valid(_multiplayer):
		pid = _multiplayer.get_unique_id()
	elif is_instance_valid(multiplayer):
		pid = multiplayer.get_unique_id()
	else:
		pid = -1

	var log_color : Color
	var log_prefix : String

	match pid:
		-1: # OFFLINE
			log_color = Color.WHITE_SMOKE
			log_prefix = ""
		1: # SERVER
			log_color = Color.MEDIUM_VIOLET_RED
			log_prefix = "SERVER"
		_: # CLIENT
			log_color = _get_color_from_pid(pid)
			log_prefix = str(pid).left(6)

	var args : Array
	args.append(log_color.to_html(false)) # color
	args.append(line_marker)
	args.append(log_prefix)
	var msg : String
	if what is Array:
		for i in what:
			msg += str(str(i).strip_edges()) + ' '
	else:
		msg = str(what)

	msg.strip_edges()
	args.append(msg)

	print_rich("[color=%s]%c [b]%s[/b] [i]%s" % args)
