@tool # Needed so it runs in editor.
extends EditorScenePostImport

# This sample changes all node names.
# Called right after the scene is imported and gets the root node.


func _post_import(scene):
	# Change all node names to "modified_[oldnodename]"
	print_rich("[b][color=44BBFF]Scene Import PostProcess for %s [/color][/b]" % [scene.name])
	iterate(scene)
	print_rich("[color=44BBFF]%s imported OK[/color]" % [scene.name])
	return scene # Remember to return the imported scene


func process(node : Node) -> Node:
	if node is MeshInstance3D:
		var mdt = MeshDataTool.new()
		var st = SurfaceTool.new()
		var mesh = node.mesh
		#st.append_from(mesh, 0, Transform3D.IDENTITY)
		#st.
		#st.commit(mesh)
		#mesh.

		#mdt.create_from_surface(mesh, 0)
		st.create_from(mesh, 0)
		for i in mdt.get_vertex_count():
			var vm = mdt.get_vertex_color(i)
			print(vm)
			#mdt.
			#mdt.set_vertex_uv(i, )

		#for i in
		#st.

		node.mesh = mesh

	return node


func iterate(node):
	if node != null:
		print("Processing node %s (%s)" % [node.name, str(node)])

		node = process(node)

		for child in node.get_children():
			iterate(child)
