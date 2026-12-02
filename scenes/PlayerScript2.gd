class_name PlayerController extends CharacterBody3D

@export var debug : bool = false
@export_category("References")
@export var camera : CameraController
@export var state_chart : StateChart
@export var standing_collision : CollisionShape3D
@export var crouching_collision : CollisionShape3D
@export var ray_cast_head : RayCast3D
@export var ray_cast_feet : RayCast3D
@export var ray_cast_feet_down : RayCast3D
@export var ledge_check : ShapeCast3D
@export var camera_effects : CameraEffects
@export var crouch_check : ShapeCast3D
@export var interaction_raycast : RayCast3D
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
@export_category("Movemenet Feel")
@export var enableMovemenFeel : bool = true
@export var coyote_time : float = 0.2
@export var input_buffer : float = 0.2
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
var coyote_time_value : float = 0
var input_buffer_value : float = 0

var isLedgeClimbing :bool = false

func _ready():
	$StateChartDebugger.DebuggerHistory

func _process(delta: float) -> void:
	#if(not ray_cast_head.is_colliding() and is_on_wall() and interaction_raycast.is_colliding()):
		#print(true)
	#print(ledge_check.is_colliding(),is_facing_wall())
	pass
	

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
	
	else:
		if not ray_cast_feet.is_colliding() and not ledge_check.is_colliding():
			#print("S")
			#_movement_velocity.y = 0
			velocity = climb_dir * ledge_climb_speed
			if(ray_cast_feet_down.is_colliding()):
				isLedgeClimbing = false
			
		else:
			#print(ledge_check.is_colliding())
			velocity.z = 0
			velocity.x = 0
			velocity.y = ledge_climb_speed
	move_and_slide()
	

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
	velocity.y += jump_velocity
	
func air_jump() -> void:
	velocity.y = jump_velocity * air_jump_multiplier

func ledgeClimb():
	#print("SA")
	velocity.y = 0
	velocity.x = 0
	#print(ray_cast_feet.is_colliding())
	
		

func _input(event: InputEvent) -> void:
	if(event.is_action_pressed("Escape")):
		get_tree().quit()

func check_fall_speed() -> bool:
	if current_fall_velocity < fall_velocity_threshold:
		current_fall_velocity = 0.0
		return true
	else:
		current_fall_velocity = 0.0
		return false
		

func decreaseJump():
	velocity.y *= 0.5

func can_jump() -> bool:
	
	return is_on_floor() or coyote_time_value >= 0
	


func is_facing_wall(threshold := 0.9) -> bool:
	#ledge_check.force_shapecast_update()
	if not ledge_check.is_colliding():
		return false

	var normal := ledge_check.get_collision_normal(0)
	var flat_normal := Vector3(normal.x, 0.0, normal.z)
	if flat_normal.length_squared() < 0.001:
		return false  # floor/ceiling hit, or zero normal from overlap

	var into_wall := -flat_normal.normalized()
	forward = -global_basis.z
	forward.y = 0.0
	forward = forward.normalized()
	
	var target_basis := Basis.looking_at(into_wall, Vector3.UP)
	#global_basis = target_basis
	
	climb_dir = Vector3(into_wall.x, 0.0, into_wall.z).normalized()
	camera.get_wall_tilt(target_basis)
	return forward.dot(into_wall) >= threshold
	
func can_ledge_climb() -> bool:
	return is_facing_wall() and not ray_cast_head.is_colliding() and is_on_wall() and ledge_check.is_colliding()
		
