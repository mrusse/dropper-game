extends Button

func _on_pressed() -> void:
	get_tree().reload_current_scene()
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	
