extends StaticBody3D

@export var mesh: MeshInstance3D
@export var collision: CollisionShape3D

enum Types {NORMAL, SIDE_SCROLLING, TOP_DOWN}
@export var type := Types.NORMAL

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	Global.refresh_blocks.connect(refresh_block)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func refresh_block(target_mode: int):
	var tween_time := .5
	var target_a := 1.0
	var target_col := Color("ffffffff")
	collision.disabled = false
	match target_mode:
		Global.Mode.TOP_DOWN:
			var y_layer = round(global_position.y)
			collision.disabled = type == Types.SIDE_SCROLLING
			target_a = 1 - clamp(abs(Global.current_layer_y - y_layer) * 0.15, 0, 1)
		Global.Mode.SIDE_SCROLLING:
			var z_layer = round(global_position.z)
			collision.disabled = z_layer != Global.current_layer_z or type == Types.TOP_DOWN
			target_a = 1 - clamp(abs(Global.current_layer_z - z_layer) * 0.25, 0, 1)
	match type:
		Types.SIDE_SCROLLING:
			target_col = Color("83a8b4ff")
		Types.TOP_DOWN:
			target_col = Color("b89c63ff")
	var t = create_tween().set_trans(Tween.TRANS_QUINT).set_ease(Tween.EASE_OUT).set_parallel()
	if target_a < 1:
		target_a *= 0.75
	
	if type == Types.SIDE_SCROLLING and target_mode == Global.Mode.TOP_DOWN:
		target_a *= 0.1
	elif type == Types.TOP_DOWN and target_mode == Global.Mode.SIDE_SCROLLING:
		target_a *= 0.1

	
	var multiplier = clamp(target_a * 1.5, 0.0, 1.0)
	target_col.r *= multiplier
	target_col.g *= multiplier
	target_col.b *= multiplier
	target_col.a = target_a
	t.tween_property(mesh.mesh.material, "albedo_color", target_col, tween_time)

	
