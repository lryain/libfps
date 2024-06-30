@tool # Needed so it runs in editor.
extends EditorScenePostImport

var material_lib_path = "res://data/game/materials/"

static var material_lib : Dictionary

# This sample changes all node names.
# Called right after the scene is imported and gets the root node.
func _post_import(scene):
	print("Analyzing material library...")

	find_materials_in_path(material_lib_path)

	print("Finished analyzing material library. Found %d materials:\n%s" % [material_lib.keys().size(), var_to_str(material_lib)])

	# Change all node names to "modified_[oldnodename]"
	#iterate(scene)
	return scene # Remember to return the imported scene


func find_materials_in_path(path: String):
	var dir = DirAccess.open(path)
	print(error_string(dir.get_open_error()))

	var files = dir.get_files()

	print(files)
	for i in files:
		var file_path = path.path_join(i)
		print("Loading material %s" % [file_path])
		var mat = load(file_path)
		print(mat)
		print("Found material %s in %s" % [mat.name, i])
		material_lib[mat.name] = mat

	var subdirs = dir.get_directories()
	print(subdirs)
	for i in subdirs:
		find_materials_in_path(path.path_join(i))


func iterate(node):
	if node != null:
		node.name = "modified_" + node.name
		for child in node.get_children():
			iterate(child)
