extends Button
@export var menu_camera: Camera3D
@export var proto_controller: Node3D
@export var arrow_sign: StaticBody3D
@export var main_menu: CanvasLayer
@export var score_canvas: CanvasLayer
@export var fps_canvas: CanvasLayer
@export var touch_canvas: CanvasLayer

func _on_pressed() -> void:
	var seed_text := $"../SettingsPanel/SeedText" as LineEdit
	if seed_text.text != "":
		GameState.has_set_seed = true
		GameState.set_seed = int(seed_text.text)
		
		var cat_song := get_tree().get_first_node_in_group("cat_song") as AudioStreamPlayer
		GameState.music_position = cat_song.get_playback_position()
		get_tree().reload_current_scene()
		return
		
	grab_focus()
	main_menu.visible = false

	get_viewport().gui_release_focus()
	await get_tree().process_frame
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)

	touch_canvas.visible = true
	menu_camera.current = false
	menu_camera.visible = false
	proto_controller.visible = true
	proto_controller.can_move = true
	arrow_sign.visible = true
	score_canvas.visible = true
	fps_canvas.visible = true
