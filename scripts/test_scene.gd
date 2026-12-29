extends Node3D

@export var PlayerBody : Node3D
@export var startPos : Vector3


signal playerFell

var pos_to_reset = -3

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if PlayerBody.global_position.y < pos_to_reset:
		PlayerBody.global_position = startPos
		playerFell.emit()

func hideSkip():
	$CanvasLayer/Label.visible = false
	
func showSkip():
	$CanvasLayer/Label.visible = true
