extends CharacterBody3D

@export var SPEED = 5.0

@export_group("Nodes")
@export var main: Node2D
@export var anim: AnimatedSprite2D
@export var sprite: Sprite3D
@export var sprite_initial_scale := Vector3.ONE

@export_group("Jump")
@export var JUMP_VELOCITY = 9.8
@export var coyote_time := 0.1
@export var jump_buffer_time := 0.15
@export var coyote_timer: Timer
@export var jump_buffer_timer: Timer

enum Mode {SIDE_SCROLLING, TOP_DOWN, TRANSITION}
var current_mode := Mode.SIDE_SCROLLING

var was_on_floor := false


func _physics_process(delta: float) -> void:
	match current_mode:
		Mode.SIDE_SCROLLING:
			var direction := Input.get_axis("left", "right")
			if direction:
				velocity.x = direction * SPEED
				if direction > 0:
					anim.flip_h = true
				else:
					anim.flip_h = false
				anim.play("walk_side")
				if !is_on_floor():
					anim.pause()
			else:
				velocity.x = move_toward(velocity.x, 0, SPEED)
				anim.play("idle_side")
			
			if was_on_floor and !is_on_floor() and velocity.y <= 0.0:
				coyote_timer.start(coyote_time)
			
			if Input.is_action_just_pressed("jump"):
				jump_buffer_timer.start(jump_buffer_time)
						
			if (is_on_floor() or coyote_timer.time_left) and jump_buffer_timer.time_left:
				velocity.y = JUMP_VELOCITY
				coyote_timer.stop()
				jump_buffer_timer.stop()
				anim.play("idle_side")
			
			elif Input.is_action_just_released("jump") and velocity.y > 0:
				velocity.y /= 2.0
			
			if !is_on_floor():
				velocity += get_gravity() * delta
				sprite.scale = sprite.scale.lerp(sprite_initial_scale * Vector3(0.65, 1.35, 1), 20.0 * delta)
			
			if is_on_floor() and !was_on_floor:
				sprite.scale = sprite_initial_scale * Vector3(1.35, 0.65, 1)
			
			was_on_floor = is_on_floor()
			
			sprite.scale = sprite.scale.lerp(sprite_initial_scale * Vector3.ONE, delta * 20.0)
			
			velocity.z = 0
		
		Mode.TOP_DOWN:
			# Get the input direction and handle the movement/deceleration.
			# As good practice, you should replace UI actions with custom gameplay actions.
			var input_dir := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
			var direction := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
			if direction:
				velocity.x = direction.x * SPEED
				velocity.z = direction.z * SPEED
			else:
				velocity.x = move_toward(velocity.x, 0, SPEED)
				velocity.z = move_toward(velocity.z, 0, SPEED)
			velocity.y = 0
	
	move_and_slide()
