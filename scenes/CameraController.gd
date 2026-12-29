class_name CameraController extends Node3D

@export var debug : bool = false
@export_category("References")
@export var player_controller : PlayerController
@export var component_mouse_capture : MouseCaptureComponent
@export_category("Camera Settings")
@export_group("Camera Tilt")
@export_range(-90, -60) var tilt_lower_limit : int = -90
@export_range(60, 90) var tilt_upper_limit : int = 90
@export_group("Crouch Vertical Movement")
@export var crouch_offset : float = 0.0
@export var crouch_speed : float = 3.0

var _rotation : Vector3

@export var wall_tilt_degrees: float = 15.0 
@export var tilt_speed: float = 6.0
var to_target : Vector3

const DEFAULT_HEIGHT : float = 0.5
var sensitivity_scale : float = 0.3

func _ready() -> void:
	sensitivity_scale = Utils.sensitivity

func _process(delta: float) -> void:
	if(not player_controller.isLedgeClimbing):
		
		update_camera_rotation(component_mouse_capture._mouse_input)
	else:
		tilt_towards_wall(delta)
func update_camera_rotation(input: Vector2) -> void:
	input *= sensitivity_scale
	_rotation.x += input.y
	_rotation.y += input.x
	_rotation.x = clamp(_rotation.x, deg_to_rad(tilt_lower_limit), deg_to_rad(tilt_upper_limit))
	
	var _player_rotation = Vector3(0.0,_rotation.y,0.0)
	var _camera_rotation = Vector3(_rotation.x,0.0,0.0)
	
	transform.basis = Basis.from_euler(_camera_rotation)
	player_controller.update_rotation(_player_rotation)
	
	rotation.z = 0.0

func _unhandled_key_input(event):
	if event.pressed:
		if event.keycode == KEY_EQUAL and sensitivity_scale < 1:
			sensitivity_scale *= 1.1
			Utils.sensitivity = sensitivity_scale
		elif event.keycode == KEY_MINUS and sensitivity_scale > 0.05:
			sensitivity_scale *= 0.9
			Utils.sensitivity = sensitivity_scale


func update_camera_height(delta: float, direction: int) -> void:
	if position.y >= crouch_offset and position.y <= DEFAULT_HEIGHT:
		position.y = clampf(position.y + (crouch_speed * direction) * delta, crouch_offset, DEFAULT_HEIGHT)

func get_wall_tilt(target_pos: Basis):
	to_target = target_pos.get_euler()
	#print("                     ")
	#_rotation = target_pos.get_euler()
	#player_controller.update_rotation(_rotation)

func tilt_towards_wall(delta : float) -> void:
	#print(_rotation)
	var weight: float = clamp(5.0 * delta, 0.0, 1.0)

	#_rotation.x = lerp(_rotation.x, to_target.x, weight)
	_rotation.y = lerp_angle(_rotation.y, to_target.y, weight)
	_rotation.z = 0.0
	var _player_rotation = Vector3(0.0,_rotation.y,0.0)
	var _camera_rotation = Vector3(_rotation.x,0.0,0.0)
	
	transform.basis = Basis.from_euler(_camera_rotation)
	player_controller.update_rotation(_player_rotation)
	
	rotation.z = 0.0
