extends CharacterBody3D

func recieve_update_from_server(data : Dictionary):
	position = data.pos
