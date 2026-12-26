extends StaticBody3D

@export var mesh: MeshInstance3D
@export var collision: CollisionShape3D

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	Global.refresh_blocks.connect(refresh_block)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func refresh_block(target_mode: int):
	var tween_time := .5
	var target_a := 1.0
	collision.disabled = false
	match target_mode:
		Global.Mode.TOP_DOWN:
			var y_layer = round(global_position.y)
			target_a = 1 - clamp(abs(Global.current_layer_y - y_layer) * 0.15, 0, 1)
			
		Global.Mode.SIDE_SCROLLING:
			var z_layer = round(global_position.z)
			collision.disabled = z_layer != Global.current_layer_z
			target_a = 1 - clamp(abs(Global.current_layer_z - z_layer) * 0.25, 0, 1)
	
	var t = create_tween().set_trans(Tween.TRANS_QUINT).set_ease(Tween.EASE_OUT).set_parallel()
	var target_col := Color("ffffffff")
	if target_a < 1:
		target_a *= 0.75
	target_col.r = target_a
	target_col.g = target_a
	target_col.b = target_a
	target_col.a = target_a
	t.tween_property(mesh.mesh.material, "albedo_color", target_col, tween_time)
	
