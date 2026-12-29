extends AnimatableBody3D

@export var shake_time = 0.6
@export var shake_amount = 0.05
@export var fall_gravity = 20.0
@export var reset_time = 3.0

enum State { IDLE, SHAKING, FALLING }
var state = State.IDLE
var timer = 0.0
var fall_speed = 0.0

@onready var mesh = $MeshInstance3D
@onready var mesh_start = mesh.position
@onready var start_pos = position


func _on_body_entered(body):
	if state == State.IDLE and body.is_in_group("player"):
		state = State.SHAKING
		timer = 0.0

func _physics_process(delta):
	if state == State.IDLE:
		return
	timer += delta

	if state == State.SHAKING:
		mesh.position = mesh_start + Vector3(
			randf_range(-shake_amount, shake_amount), 0,
			randf_range(-shake_amount, shake_amount))
		if timer >= shake_time:
			mesh.position = mesh_start
			state = State.FALLING
			timer = 0.0

	elif state == State.FALLING:
		fall_speed += fall_gravity * delta
		position.y -= fall_speed * delta
		if timer >= reset_time:
			position = start_pos
			fall_speed = 0.0
			state = State.IDLE


func _on_area_3d_body_entered(body: Node3D) -> void:
	
	if state == State.IDLE and body.is_in_group("player"):
		state = State.SHAKING
		timer = 0.0 # Replace with function body.
