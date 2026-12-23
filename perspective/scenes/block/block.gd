extends StaticBody3D

@export var mesh: MeshInstance3D
@export var collision: CollisionShape3D

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	Global.transition.connect(check_layer)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func check_layer():
	var z_layer = round(position.z)
	mesh.mesh.material.albedo_color.a = 1
	collision.disabled = false
	if Global.current_mode == Global.Mode.TOP_DOWN:
		await Global.transitioned
		mesh.mesh.material.albedo_color.a = 1 - clamp(abs(Global.current_layer_z - z_layer) * 0.2, 0, 1)
		collision.disabled = z_layer != Global.current_layer_z
		
