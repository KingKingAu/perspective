extends Node3D

@export var cam_centre: Node3D
@export var cam: Camera3D
@export var cam_bounds_min: Vector3
@export var cam_bounds_max: Vector3

@export var player: CharacterBody3D

@export var environment: WorldEnvironment
@export var light: Light3D
@export var day_env: Environment
@export var day_light: Light3D
@export var night_env: Environment
@export var night_light: Light3D

var cam_pos = { #this is relative to player
	Global.Mode.SIDE_SCROLLING: Vector3(0, 4, 8),
	Global.Mode.TOP_DOWN: Vector3(0, 10, 8)
}

var cam_rots = {
	Global.Mode.SIDE_SCROLLING: Vector3.ZERO,
	Global.Mode.TOP_DOWN: Vector3(-45, 0, 0)
}

var types = [
	TYPE_COLOR,
	TYPE_VECTOR2,
	TYPE_VECTOR3,
	TYPE_INT,
	TYPE_FLOAT,
]

var sky_material: ProceduralSkyMaterial

var shard_count := 0

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	if environment.environment.sky.sky_material:
		sky_material = environment.environment.sky.sky_material
	
	Global.transition.connect(transition)
	Global.transition.emit()
	Global.transition.emit()
	Global.transition.emit()
	player.room_changed.connect(room_changed)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	var local_player_pos = cam_centre.get_parent().to_local(player.global_position)
	
	var clamped = local_player_pos.clamp(cam_bounds_min, cam_bounds_max)
	cam_centre.position = cam_centre.position.lerp(clamped, 12.0 * delta)


func transition():
	var target_mode: int
	var target_env: Environment
	var target_light: Light3D
	match Global.current_mode:
		Global.Mode.TRANSITION:
			return
		Global.Mode.TOP_DOWN:
			target_mode = Global.Mode.SIDE_SCROLLING
			target_env = night_env
			target_light = night_light
		Global.Mode.SIDE_SCROLLING:
			target_mode = Global.Mode.TOP_DOWN
			target_env = day_env
			target_light = day_light
	
	Global.refresh_blocks.emit(target_mode)
	
	Global.current_mode = Global.Mode.TRANSITION
	var t = create_tween().set_trans(Tween.TRANS_QUINT).set_ease(Tween.EASE_OUT).set_parallel()
	var tween_time = 1
	t.tween_property(cam, "rotation_degrees", cam_rots[target_mode], tween_time)
	t.tween_property(cam, "position", cam_pos[target_mode], tween_time)
	t.tween_property(player, "global_position:z", Global.current_layer_z, tween_time)
	
	for prop in environment.environment.get_property_list():
		if prop.usage & PROPERTY_USAGE_EDITOR:
			var valid_type := false
			for type in types:
				if prop.type == type:
					valid_type = true
			if !valid_type:
				if prop.type == TYPE_BOOL:
					environment.environment.set(prop.name, target_env.get(prop.name))
				continue
			t.tween_property(environment.environment, prop.name, target_env.get(prop.name), tween_time)
	
	if sky_material:
		for prop in sky_material.get_property_list():
			if prop.usage & PROPERTY_USAGE_EDITOR:
				var valid_type := false
				for type in types:
					if prop.type == type:
						valid_type = true
				if !valid_type:
					if prop.type == TYPE_BOOL:
						environment.environment.set(prop.name, target_env.get(prop.name))
					continue
				t.tween_property(sky_material, prop.name, target_env.sky.sky_material.get(prop.name), tween_time)
	
	for prop in light.get_property_list():
		if prop.usage & PROPERTY_USAGE_EDITOR:
			var valid_type := false
			for type in types:
				if prop.type == type:
					valid_type = true
			if !valid_type:
				continue
			t.tween_property(light, prop.name, target_light.get(prop.name), tween_time)
	
	await t.finished

	Global.current_mode = target_mode
	

func room_changed(room: Area3D):
	cam_centre.reparent(room, true)


func _on_death_body_entered(body: Node3D) -> void:
	if body == player:
		player.respawn()
