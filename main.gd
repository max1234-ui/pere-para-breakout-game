extends Node

func _process(_delta):
	if is_inside_tree():
		var bricks = get_tree().get_node_count_in_group("bricks")
		if bricks == 0:
			get_tree().reload_current_scene()
			return
		if $CharacterBody2D.position.y >= 568.0:
			get_tree().reload_current_scene()
