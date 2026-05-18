extends  Area2D

func body_eterned(body):
	if body.is_in_group("player"):
		get_tree().change_scene_to_file("res://Начало.tscn")
