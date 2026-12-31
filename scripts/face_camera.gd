extends Node3D
# Mantiene el nodo de cara a la cámara sin perder la escala de sus hijos

func _ready() -> void:
	process_priority = 100   # después de que se mueva la cámara
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF

func _process(_delta: float) -> void:
	var cam := get_viewport().get_camera_3d()
	if cam != null:
		global_basis = cam.global_basis
