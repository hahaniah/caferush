extends Control

func _ready():
	$PlayBtn.pressed.connect(func():
		get_tree().change_scene_to_file("res://scenes/levels.tscn")
	)
