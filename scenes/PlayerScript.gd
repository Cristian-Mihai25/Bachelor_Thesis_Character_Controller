extends CharacterBody3D
class_name PlayerController2

const SPEED = 5.0
const JUMP_VELOCITY = 4.5
const SENSITIVITY = 0.005
@onready var sprint_multiplier = 2.2

@onready var head = $Head
@onready var camera_3d: Camera3D = $Head/Camera3D

@onready var extra_jumps = 1
@onready var extra_jumps_val = 1
@onready var extra_jump_modifier = 0.75

@onready var wall_running_speed : float = 2.5
@onready var wall_jump_velocity : float = 2.5
@onready var wall_jump_push : float = 3

var _capture_mouse : bool
var _mouse_input : Vector2


func _ready() -> void:
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)

func _process(delta: float) -> void:
	_mouse_input = Vector2.ZERO

func _physics_process(delta: float) -> void:
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta
	else:
		extra_jumps_val = extra_jumps

	var speed = SPEED
	if Input.is_action_pressed("shift"):
		speed *= sprint_multiplier

	# Handle jump.
	if Input.is_action_just_pressed("ui_accept"):
		if(is_on_wall()):
			velocity.y = wall_jump_velocity
			var wall_normal = get_wall_normal()
			velocity.x = wall_normal.x * wall_jump_push
			velocity.z = wall_normal.z * wall_jump_push
		elif(is_on_floor()):
			velocity.y = JUMP_VELOCITY
		elif(extra_jumps_val>0):
			velocity.y = JUMP_VELOCITY * extra_jump_modifier
			extra_jumps_val -= 1

	# Get the input direction and handle the movement/deceleration.
	# As good practice, you should replace UI actions with custom gameplay actions.
	var input_dir := Input.get_vector("left", "right", "up", "down")
	var direction = (head.transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	if is_on_wall() and not is_on_floor() :
		var climb_input = Input.get_axis("down", "up")  # S = -1, W = +1

		if climb_input != 0:
			velocity.y = climb_input * wall_running_speed
		else:
			velocity.y = 0 
		
		
		velocity.z = direction.z * wall_running_speed
		velocity.x = direction.x * wall_running_speed
	elif is_on_floor():
		if direction:
			velocity.x = direction.x * speed
			velocity.z = direction.z * speed
			
		else:
			velocity.x = lerp(velocity.x, direction.x * speed, delta * 7.0)
			velocity.z = lerp(velocity.z, direction.z * speed, delta * 7.0)
	else:
		velocity.x = lerp(velocity.x, direction.x * speed, delta * 2.0)
		velocity.z = lerp(velocity.z, direction.z * speed, delta * 2.0)

	move_and_slide()

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("Escape"):
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
