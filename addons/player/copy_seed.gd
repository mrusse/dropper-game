extends TextureButton

func _ready() -> void:
	pass

func _on_pressed() -> void:
	var block_spawner := get_tree().get_first_node_in_group("block_spawner") as Node3D
	var rng_seed = str(block_spawner.rng.seed)
	var current_clipboard = DisplayServer.clipboard_get()
	DisplayServer.clipboard_set(rng_seed)
