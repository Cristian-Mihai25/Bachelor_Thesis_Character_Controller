class_name PlayerController extends CharacterBody3D

@export var debug : bool = false
@export_category("References")
@export var camera : CameraController
@export var state_chart : StateChart
@export var standing_collision : CollisionShape3D
@export var crouching_collision : CollisionShape3D
@export var eye_ray_cast : RayCast3D
@export var head_ray_cast : RayCast3D
@export var head_check_cast : ShapeCast3D
@export var feet_ray_cast : RayCast3D
@export var feet_ray_cast_down : RayCast3D
@export var ledge_check : ShapeCast3D
@export var camera_effects : CameraEffects
@export var crouch_check : ShapeCast3D
@export_category("Movement Settings")
@export_group("Easing")
@export var acceleration : float = 0.2
@export var deceleration : float = 0.5
@export_group("Speed")
@export var default_speed : float = 7.0
@export var sprint_speed : float = 3.0
@export var crouch_speed : float = -5.0
@export_category("Jump Settings")
@export var jump_velocity : float = 5.0
@export var fall_velocity_threshold : float = -5
@export var air_jumps : int = 1
@export var air_jump_multiplier : float = 0.75
@export_category("Movement Feel")
# Toggles coyote time and jump buffering
@export var enableMovementFeel : bool = true
# Seconds after leaving a ledge during which you can still jump
@export var coyote_time : float = 0.2
# Seconds a jump press is remembered before landing
@export var jump_buffer : float = 0.2
# Time left in each window (0 or less means inactive)
var coyote_time_value : float = -1
var jump_buffer_value : float = -1
@export_category("Wall related")
@export var ledge_climb_speed : float = 5

var air_jumps_available : int = 0
var _input_dir : Vector2 = Vector2.ZERO
var _movement_velocity : Vector3 = Vector3.ZERO
var sprint_modifier : float = 0.0
var crouch_modifier : float = 0.0
var speed : float = 0.0
var current_fall_velocity: float
var forward : Vector3
var climb_dir : Vector3


var isLedgeClimbing :bool = false

func _ready():
	$StateChartDebugger.DebuggerHistory
	

func _process(delta: float) -> void:
	if(enableMovementFeel):
		coyote_time_value -= delta
		jump_buffer_value -= delta
	
	
	#print(enableMovemenFeel)
	#if(not head_ray_cast.is_colliding() and is_on_wall() and eye_ray_cast.is_colliding()):
		#print(true)
	#print(ledge_check.is_colliding(),is_facing_wall())
	
	

func _physics_process(delta: float) -> void:
	if not is_on_floor() and not isLedgeClimbing:
		velocity += get_gravity() * delta
		
	var speed_modifier = sprint_modifier + crouch_modifier
	speed = default_speed + speed_modifier
	
	
		
	_input_dir = Input.get_vector("left", "right", "forward", "backward")
	var current_velocity = Vector2(_movement_velocity.x, _movement_velocity.z)
	var direction = (transform.basis * Vector3(_input_dir.x, 0, _input_dir.y)).normalized()
	
	if direction:
		current_velocity = lerp(current_velocity, Vector2(direction.x, direction.z) * speed, acceleration)
	else:
		current_velocity = current_velocity.move_toward(Vector2.ZERO, deceleration)
	if(not isLedgeClimbing):
		_movement_velocity = Vector3(current_velocity.x, velocity.y, current_velocity.y)
		
		
		velocity = _movement_velocity
		
	# If the isLedgeClimbing variable is true, perform this action:
	else:
		# The script basically checks if we have made it past the ground and if so,
		# moves the player forward until it can safely land on the ground
		# Otherwise the player is moved upwards.
		if not feet_ray_cast.is_colliding() and not ledge_check.is_colliding():
			print(ledge_check.is_colliding())
			velocity = climb_dir * ledge_climb_speed
			if(feet_ray_cast_down.is_colliding()):
				isLedgeClimbing = false
		else:
			velocity.z = 0
			velocity.x = 0
			velocity.y = ledge_climb_speed
	move_and_slide()
	
func handleJumpBufferTime():
	if (not enableMovementFeel):
		return
	jump_buffer_value = jump_buffer

func handleCoyoteTime():
	if(not enableMovementFeel):
		return
	coyote_time_value = coyote_time

func bufferJump():
	return jump_buffer_value >= 0

func update_rotation(rotation_input) -> void:
	global_transform.basis = Basis.from_euler(rotation_input)


func sprint() -> void:
	sprint_modifier = sprint_speed
	
	
func walk() -> void:
	sprint_modifier = 0.0


func stand() -> void:
	crouch_modifier = 0.0
	standing_collision.disabled = false
	crouching_collision.disabled = true
	
	
func crouch() -> void:
	crouch_modifier = crouch_speed
	standing_collision.disabled = true
	crouching_collision.disabled = false


func jump() -> void:
	velocity.y = jump_velocity
	# Start the timer
	$TimerMinimumJump.start()
	
func can_cut_jump():
	return $TimerMinimumJump.time_left == 0


func air_jump() -> void:
	velocity.y = jump_velocity * air_jump_multiplier

func ledgeClimb():
	# Stop the player from moving whenever a ledge Climb begins
	isLedgeClimbing = true
	velocity.y = 0
	velocity.x = 0


func _input(event: InputEvent) -> void:
	if(event.is_action_pressed("Escape")):
		get_tree().quit()
	if event is InputEventMouseButton and event.pressed:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func check_fall_speed() -> bool:
	if current_fall_velocity < fall_velocity_threshold:
		current_fall_velocity = 0.0
		return true
	else:
		current_fall_velocity = 0.0
		return false
		

func decreaseJump():
	print("SA")
	velocity.y *= 0.5

func can_jump() -> bool:
	
	return is_on_floor() or coyote_time_value >= 0
	

#Threshold is a cosine: 1.0 is exactly head-on, while 0.8 is within about 37 degrees.
func is_facing_wall(threshold := 0.8) -> bool:
	
	#If the ray is not even colliding, we can return false immediatelly
	#This way it is possible to check for wall proximity at the same time
	if(not eye_ray_cast.is_colliding()):
		return false
	
	# Direction pointing straight out of the surface that was hit
	var normal := eye_ray_cast.get_collision_normal()
	
	# Ignore the vertical direction
	var flat_normal := Vector3(normal.x, 0.0, normal.z)
	
	# Flip it to point into the wall
	var into_wall := -flat_normal.normalized()
	
	# Get the direction the character faces (-Z is forward in Godot)
	forward = -global_basis.z
	
	# The dot product is 1 when head-on and 0 when sideways
	# If it is below the given threshold return false
	if forward.dot(into_wall) < threshold:
		return false
	
	# This code snippet makes the camera slowly tilt up as the player ledge climbs
	var target_basis := Basis.looking_at(into_wall, Vector3.UP)
	camera.get_wall_tilt(target_basis)
	
	# Save the direction towards the wall for the climb
	climb_dir = into_wall
	
	# Reaching this point means the ledge climb is available
	return true
	
func can_ledge_climb() -> bool:
	return is_facing_wall() and not head_ray_cast.is_colliding() and not head_check_cast.is_colliding()
		
