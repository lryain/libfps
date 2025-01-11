extends "res://addons/gd-plug/plug.gd"

func _plugging():
	plug("https://codeberg.org/Liblast/liblast-framework.git", {"include": ["addons/liblast_framework/"]})
	plug("https://github.com/gd-3d/gltf-extension-library.git", {"install_root": "addons/gltf_extension_library", "include": ["."]})
	plug("https://github.com/gd-3d/bless-godot.git", {"install_root": "addons/bless_godot", "include": ["."], "dev": true})
	plug("https://github.com/Ark2000/PankuConsole.git", {"dev": true})
	plug("https://github.com/EinRainerZufall/godot_tree_table.git", {"dev": true})
	plug("https://github.com/anthonyec/godot_little_camera_preview.git", {"dev": true})
	plug("https://github.com/OrigamiDev-Pete/TODO_Manager.git", {"dev": true})
	plug("https://github.com/victormajida/project-time-tracker", {"dev": true})
	plug("https://github.com/imjp94/gd-plug-ui.git", {"dev": true})
	pass
