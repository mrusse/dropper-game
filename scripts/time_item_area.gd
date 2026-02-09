extends Area3D

@export var pickup_sfx: AudioStream
@export var pickup_volume_db: float = 0.0

func _on_body_entered(body: Node3D) -> void:
	if not body.is_in_group("player"):
		return
	print("Time Picked Up")
	
	var inv_label := get_tree().get_first_node_in_group("inv_number") as Label
	var inv_label_number = int(inv_label.text)
	
	if inv_label_number == 0:
		inv_label.visible = true
		var inv_icon_time := get_tree().get_first_node_in_group("inv_time") as TextureRect
		var inv_icon_empty := get_tree().get_first_node_in_group("inv_empty") as TextureRect
		inv_icon_time.visible = true
		inv_icon_empty.visible = false
	
	inv_label_number += 1
	inv_label.text = str(inv_label_number)
	
	play_pickup_sound()
	queue_free()

func play_pickup_sound() -> void:
	var p := AudioStreamPlayer3D.new()
	p.stream = pickup_sfx
	p.volume_db = pickup_volume_db
	p.bus = "SFX"
	p.process_mode = Node.PROCESS_MODE_ALWAYS

	get_tree().current_scene.add_child(p)
	p.global_position = global_position
	p.finished.connect(p.queue_free)
	p.play()
