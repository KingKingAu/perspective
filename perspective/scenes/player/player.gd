extends CharacterBody3D

@export var SPEED = 5.0

@export_group("Nodes")
@export var main: Node3D
@export var anim: AnimatedSprite2D
@export var sprite: Sprite3D
@export var sprite_initial_scale := Vector3.ONE

@export_group("Jump")
@export var JUMP_VELOCITY = 9.8
@export var coyote_time := 0.1
@export var jump_buffer_time := 0.15
@export var coyote_timer: Timer
@export var jump_buffer_timer: Timer

var was_on_floor := false

var last_y := 0

func _physics_process(delta: float) -> void:
	match Global.current_mode:
		Global.Mode.SIDE_SCROLLING:
			var direction := Input.get_axis("left", "right")
			if direction:
				velocity.x = direction * SPEED
				if direction > 0:
					anim.scale.x = -1
				elif direction < 0:
					anim.scale.x = 1
				anim.play("walk_side")
			else:
				velocity.x = move_toward(velocity.x, 0, SPEED)
				anim.play(anim.animation.replace("walk", "idle"))
			
			if was_on_floor and !is_on_floor() and velocity.y <= 0.0:
				coyote_timer.start(coyote_time)
			
			if Input.is_action_just_pressed("jump"):
				jump_buffer_timer.start(jump_buffer_time)
						
			if (is_on_floor() or coyote_timer.time_left) and jump_buffer_timer.time_left:
				velocity.y = JUMP_VELOCITY
				coyote_timer.stop()
				jump_buffer_timer.stop()
				anim.play("idle" + anim.animation.erase(0, 4))
			
			elif Input.is_action_just_released("jump") and velocity.y > 0:
				velocity.y /= 2.0
			
			velocity.z = 0
		
		Global.Mode.TOP_DOWN:
			# Get the input direction and handle the movement/deceleration.
			# As good practice, you should replace UI actions with custom gameplay actions.
			var input_dir := Input.get_vector("left", "right", "up", "down")
			var direction := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
			if direction:
				velocity.x = direction.x * SPEED
				velocity.z = direction.z * SPEED
				
				if direction.x:
					if direction.x > 0:
						anim.scale.x = -1
					elif direction.x < 0:
						anim.scale.x = 1
					
					if direction.z > 0:
						anim.play("walk_front_diagonal")
					elif direction.z < 0:
						anim.play("walk_back_diagonal")
					else:
						anim.play("walk_side")
				else:
					if direction.z > 0:
						anim.play("walk_front")
					elif direction.z < 0:
						anim.play("walk_back")
				
			else:
				velocity.x = move_toward(velocity.x, 0, SPEED)
				velocity.z = move_toward(velocity.z, 0, SPEED)
				
				anim.play(anim.animation.replace("walk", "idle"))
				
			Global.current_layer_y = round(global_position.y - 2)
			Global.current_layer_z = round(global_position.z)
			
			if Global.current_layer_y != last_y:
				last_y = Global.current_layer_y
				Global.current_layer_y = Global.current_layer_y
				Global.refresh_blocks.emit(Global.Mode.TOP_DOWN)
			
		Global.Mode.TRANSITION:
			velocity = Vector3.ZERO
			anim.play("idle" + anim.animation.erase(0, 4))
			
	
	if !is_on_floor():
		velocity += get_gravity() * delta
		sprite.scale = sprite.scale.lerp(sprite_initial_scale * Vector3(0.65, 1.35, 1), 20.0 * delta)
		
		anim.play("jump" + anim.animation.erase(0, 4))
	
	if is_on_floor() and !was_on_floor:
		sprite.scale = sprite_initial_scale * Vector3(1.35, 0.65, 1)
		anim.play("idle" + anim.animation.erase(0, 4))
	
	was_on_floor = is_on_floor()
	sprite.scale = sprite.scale.lerp(sprite_initial_scale, delta * 20.0)
	
	if Input.is_action_just_pressed("transition"):
		Global.current_layer_y = roundi(global_position.y - 2)
		Global.current_layer_z = roundi(global_position.z)
		last_y = Global.current_layer_y
		Global.transition.emit()
	
	
	move_and_slide()
