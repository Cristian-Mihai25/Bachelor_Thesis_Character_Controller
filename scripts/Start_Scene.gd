extends Node3D

const SCENES = [
	"res://scenes/test_Scene.tscn",
	"res://scenes/test_SceneB.tscn",
]

func _ready():
	var path = SCENES.pick_random()
	get_tree().change_scene_to_file.call_deferred(path)
