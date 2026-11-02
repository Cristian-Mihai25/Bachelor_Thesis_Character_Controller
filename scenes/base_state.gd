class_name PlayerState extends Node

@export var debug : bool = false

var player_controller : PlayerController
@export var state_machine: PlayerStateMachine

func _ready() -> void:
	if state_machine and state_machine is PlayerStateMachine:
		player_controller = state_machine.player_controller
