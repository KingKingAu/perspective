extends Area3D

@export var mesh: MeshInstance3D
@export var collision: CollisionShape3D

@export var colour1 := Color("ffffffff")
@export var colour2 := Color("000000ff")

@export var player: CharacterBody3D
@export var teleport_coords: Marker3D

@export var shard_count_to_activate := 3
@export var active := false

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	Global.refresh_blocks.connect(refresh_portal)
	
	mesh.mesh.material.set_shader_parameter("color_one", colour1)
	mesh.mesh.material.set_shader_parameter("color_two", colour2)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func refresh_portal(target_mode: int):
	active = player.main.shard_count >= shard_count_to_activate
	mesh.visible = active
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
	if target_a < 1:
		target_a *= 0.75
	t.tween_property(mesh.mesh.material, "shader_parameter/color_one:a", target_a, tween_time)
	t.tween_property(mesh.mesh.material, "shader_parameter/color_two:a", target_a, tween_time)
	

func _on_body_entered(body: Node3D) -> void:
	if body == player and active:
		player.global_position = teleport_coords.global_position
