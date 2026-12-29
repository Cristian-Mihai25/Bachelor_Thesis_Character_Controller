extends StaticBody3D

class_name CheckPoint

@export var maxFails : int = 5
@export var nextCheckPoint : CheckPoint
@export var previousCheckPoint : CheckPoint

@export var changePos : bool = false

var visited : bool = false

var passed : bool = false
# Called when the node enters the scene tree for the first time.
var fails : int = 0

func _ready() -> void:
	if nextCheckPoint == null:
		return
	nextCheckPoint.previousCheckPoint = self as CheckPoint

func _on_area_3d_body_entered(body: Node3D) -> void:
	if body.is_in_group("player"):
		get_point()
 # Replace with function body.


func get_point():
	if visited:
		return
		
	var mat = StandardMaterial3D.new()
	mat.albedo_color = Color.GREEN
	$MeshInstance3D.material_override = mat
	
	get_tree().current_scene.startPos = global_position
	get_tree().current_scene.playerFell.connect(on_player_fell)
	get_tree().current_scene.hideSkip()
	if(previousCheckPoint != null):
		previousCheckPoint.passed = true
	visited = true
	if(changePos):
		get_tree().current_scene.pos_to_reset = -25

func on_player_fell():
	if(nextCheckPoint == null or passed):
		return
	fails += 1
	if(fails>maxFails):
		get_tree().current_scene.showSkip()

func _input(event: InputEvent) -> void:
	if(fails <= maxFails or passed):
		return
	if event.is_action_pressed("Skip"):
		if(get_tree().current_scene.playerFell.is_connected(on_player_fell)):
			#print("AS")
			get_tree().current_scene.playerFell.disconnect(on_player_fell)
		nextCheckPoint.get_point()
		get_tree().current_scene.PlayerBody.global_position = get_tree().current_scene.startPos
		
