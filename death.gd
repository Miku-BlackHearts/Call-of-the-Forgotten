extends Area2D

func _on_Area2D_body_eterned(body):
	if body.is_in_group("Player"):
		get_tree().change_scene_to_file("res://Начало.tscn")
	pass


func _on_body_entered(body) -> void:
	pass
