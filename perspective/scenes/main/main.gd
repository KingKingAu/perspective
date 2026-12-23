extends Node3D

@export var cam: Camera3D
@export var player: CharacterBody3D

var cam_pos = { #this is relative to player
	Global.Mode.SIDE_SCROLLING: Vector3(0, 2, 8),
	Global.Mode.TOP_DOWN: Vector3(0, 6, 8)
}

var cam_rots = {
	Global.Mode.SIDE_SCROLLING: Vector3.ZERO,
	Global.Mode.TOP_DOWN: Vector3(-45, 0, 0)
}

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	Global.transition.connect(transition)
	Global.transition.emit()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func transition():
	var target_mode := Global.Mode.TOP_DOWN
	match Global.current_mode:
		Global.Mode.TRANSITION:
			return
		Global.Mode.TOP_DOWN:
			target_mode = Global.Mode.SIDE_SCROLLING
	
	Global.refresh_blocks.emit(target_mode)
	
	Global.current_mode = Global.Mode.TRANSITION
	var t = create_tween().set_trans(Tween.TRANS_QUINT).set_ease(Tween.EASE_OUT).set_parallel()
	var tween_time = 1
	t.tween_property(cam, "rotation_degrees", cam_rots[target_mode], tween_time)
	t.tween_property(cam, "position", cam_pos[target_mode], tween_time)
	t.tween_property(player, "global_position:z", Global.current_layer_z, tween_time)
	await t.finished
	Global.current_mode = target_mode
	
