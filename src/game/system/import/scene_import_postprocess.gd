@tool # Needed so it runs in editor.
extends EditorScenePostImport

var material_lib_path = "res://data/game/materials/"

var material_lib_metadata_file = ".material_lib"

static var material_lib : Dictionary

# This sample changes all node names.
# Called right after the scene is imported and gets the root node.
func _post_import(scene):
	var lib_meta_path = material_lib_path.path_join(material_lib_metadata_file)

	if FileAccess.file_exists(lib_meta_path):
		var lib_metadata = FileAccess.open(lib_meta_path,FileAccess.READ)



	if material_lib.is_empty():
		print("Analyzing material library...")
		find_materials_in_path(material_lib_path)
		print("Finished analyzing material library. Found %d materials:\n%s" % [material_lib.keys().size(), var_to_str(material_lib)])
	else:
		print("Material library exists. Found %d materials:\n%s" % [material_lib.keys().size(), var_to_str(material_lib)])

	# Change all node names to "modified_[oldnodename]"
	#iterate(scene)

	iterate(scene)

	return scene # Remember to return the imported scene


func find_materials_in_path(path: String):
	var dir = DirAccess.open(path)
	print(error_string(dir.get_open_error()))


	var files = dir.get_files()

	print(files)
	for i in (files as Array[String]):
		#print(i)
		var file_path = path.path_join(i)
		print("Loading material %s from file %s" % [i, file_path])
		#var mat = load(file_path) as Material
		#if mat:
		#print("Material is ", mat)
		material_lib[i.trim_suffix(".tres")] = file_path
		#print("Found material %s in %s" % [mat.name, i])
		#else:
			#print("Loded material %s is not valid" % [i])
			#continue

	var subdirs = dir.get_directories()
	print(subdirs)
	for i in subdirs:
		find_materials_in_path(path.path_join(i))


func iterate(node):
	if not is_instance_valid(node):
		return
	var mesh_instance = node as MeshInstance3D
	if mesh_instance:
		print("Procesing %s" %[str(mesh_instance.name)])
		var surface_count = mesh_instance.mesh.get_surface_count()
		print("Mesh has %d surfaces" % [surface_count])
		for i in range(surface_count):
			var mat : Material = mesh_instance.mesh.surface_get_material(i)
			var res_name = mat.resource_name
			print("Searching for %s in material library..." % [res_name])

			if material_lib.keys().has(res_name):
				print("Setting new material resource path...")
				mat.take_over_path(material_lib[res_name])
				mat.uv1_triplanar = false
				mat.uv1_scale = Vector3.ONE
				mesh_instance.mesh.surface_set_material(i, mat)
				print("Processed %s on %s" % [res_name, mesh_instance.name]);
			else:
				print("No match found.")
	else:
		print("Node %s is not a MeshInstance" % [node.name])

	for child in node.get_children():
		iterate(child)
