extends Node3D

@export var piece_scenes: Array[PackedScene] = []
@export var player_path: NodePath
@export var platform_origin: Vector3 = Vector3.ZERO

@export var time_item_scene: PackedScene
@export var time_item_chance: float = 0.05

@export var square_size_m: float = 10.0
@export var cell_size_m: float = 3.0

@export var base_height_m: float = 10.0
@export var layer_height_step_m: float = 10.0

@export var pieces_per_layer: int = 10
@export var rotate_y_90_steps: bool = true
@export var jitter_m: float = 0.2

@export var ahead_layers: int = 6
@export var behind_layers: int = 2
@export var update_interval_s: float = 0.25

@export var center_layers_on_player: bool = true

@export var force_piece_over_player: bool = true
@export var force_piece_over_player_every_layer: bool = true

@export var base_block_material: StandardMaterial3D

var rng: RandomNumberGenerator = RandomNumberGenerator.new()
var player: Node3D

var spawned_layers: Dictionary = {}
var _accum: float = 0.0

var _mat_cache: Dictionary = {}

@export var menu_camera: Camera3D
@export var proto_controller: Node3D
@export var arrow_sign: StaticBody3D
@export var main_menu: CanvasLayer
@export var score_canvas: CanvasLayer
@export var fps_canvas: CanvasLayer
@export var touch_canvas: CanvasLayer

const C1 := Color("#00F0F0")
const C2 := Color("#0000F0")
const C3 := Color("#F0A000")
const C4 := Color("#00F000")
const C5 := Color("#A000F0")
const C6 := Color("#F00000")

const PALETTE := [C1, C2, C3, C4, C5, C6]

func _ready() -> void:
	if GameState.has_set_seed:
		rng.seed = GameState.set_seed
		print("Using set seed:", rng.seed)
		GameState.has_set_seed = false
		
		var cat_song := get_tree().get_first_node_in_group("cat_song") as AudioStreamPlayer
		cat_song.stop()
		cat_song.play(GameState.music_position)
		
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
	else:
		rng.randomize()
		print("Using random seed:", rng.seed)
	player = get_node(player_path) as Node3D
	_update_stream()

func _process(delta: float) -> void:
	_accum += delta
	if _accum >= update_interval_s:
		_accum = 0.0
		_update_stream()

func _update_stream() -> void:
	var player_y: float = player.global_position.y
	var player_layer_float: float = (player_y - base_height_m) / layer_height_step_m
	var current_layer: int = int(floor(player_layer_float))

	var min_layer: int = current_layer - behind_layers
	var max_layer: int = current_layer + ahead_layers

	for layer_idx: int in range(min_layer, max_layer + 1):
		if not spawned_layers.has(layer_idx):
			_spawn_layer(layer_idx)

	var keys: Array = spawned_layers.keys()
	for k in keys:
		var layer_idx2: int = int(k)
		if layer_idx2 < min_layer or layer_idx2 > max_layer:
			var container: Node3D = spawned_layers[layer_idx2]
			if is_instance_valid(container):
				container.queue_free()
			spawned_layers.erase(layer_idx2)

func _spawn_layer(layer_index: int) -> void:
	var y: float = base_height_m + float(layer_index) * layer_height_step_m
	var layer_root: Node3D = Node3D.new()
	layer_root.name = "Layer_%d" % layer_index
	add_child(layer_root)
	spawned_layers[layer_index] = layer_root

	var cols: int = int(floor(square_size_m / cell_size_m))
	var rows: int = int(floor(square_size_m / cell_size_m))

	var cells: Array[Vector2] = []
	cells.resize(cols * rows)

	var idx: int = 0
	for r: int in range(rows):
		for c: int in range(cols):
			var x: float = (float(c) + 0.5) * cell_size_m - square_size_m * 0.5
			var z: float = (float(r) + 0.5) * cell_size_m - square_size_m * 0.5
			cells[idx] = Vector2(x, z)
			idx += 1

	shuffle_with_rng(cells, rng)

	var count: int = pieces_per_layer
	if count > cells.size():
		count = cells.size()

	var center: Vector3 = platform_origin
	var player_pos: Vector3 = Vector3.ZERO
	if player != null:
		player_pos = player.global_position

	if center_layers_on_player and player != null:
		center = Vector3(player_pos.x, platform_origin.y, player_pos.z)

	var start_index: int = 0
	if force_piece_over_player and player != null and count > 0:
		if force_piece_over_player_every_layer:
			var spawn_time_item0: bool = false

			if time_item_scene != null:
				if rng.randf() <= time_item_chance and abs(player.velocity.y) > 49:
					spawn_time_item0 = true

			var node0: Node3D
			if spawn_time_item0:
				node0 = time_item_scene.instantiate() as Node3D
			else:
				var scene0: PackedScene = piece_scenes[
					rng.randi_range(0, piece_scenes.size() - 1)
				]
				node0 = scene0.instantiate() as Node3D

			layer_root.add_child(node0)
			node0.global_position = Vector3(player_pos.x, y, player_pos.z)

			if not spawn_time_item0:
				var c := color_for_player_height(player.global_position.y)
				apply_cached_material(node0, c)

				if rotate_y_90_steps:
					var steps0: int = rng.randi_range(0, 3)
					var rot0: Vector3 = node0.global_rotation
					rot0.y = float(steps0) * (PI * 0.5)
					node0.global_rotation = rot0
				
			start_index = 1
			count -= 1

	for i: int in range(count):
		var local_xz: Vector2 = cells[i + start_index]

		var pos: Vector3 = center + Vector3(
			local_xz.x + rng.randf_range(-jitter_m, jitter_m),
			y,
			local_xz.y + rng.randf_range(-jitter_m, jitter_m)
		)

		var scene: PackedScene = piece_scenes[rng.randi_range(0, piece_scenes.size() - 1)]
		var piece: Node3D = scene.instantiate() as Node3D
		layer_root.add_child(piece)

		piece.global_position = pos
		var c := color_for_player_height(player.global_position.y)
		apply_cached_material(piece, c)
		
		if rotate_y_90_steps:
			var steps: int = rng.randi_range(0, 3)
			var rot: Vector3 = piece.global_rotation
			rot.y = float(steps) * (PI * 0.5)
			piece.global_rotation = rot

func shuffle_with_rng(a: Array, r: RandomNumberGenerator) -> void:
	for i in range(a.size() - 1, 0, -1):
		var j := r.randi_range(0, i)
		var tmp = a[i]
		a[i] = a[j]
		a[j] = tmp
				
func apply_cached_material(node: Node, color: Color) -> void:
	if node is MeshInstance3D and base_block_material:
		(node as MeshInstance3D).material_override = get_material(color)

	for child in node.get_children():
		apply_cached_material(child, color)

func get_material(color: Color) -> StandardMaterial3D:
	if _mat_cache.has(color):
		return _mat_cache[color]

	var mat := base_block_material.duplicate() as StandardMaterial3D
	mat.albedo_color = color
	_mat_cache[color] = mat
	return mat

func color_for_player_height(y: float) -> Color:
	if y < 1000 and y > -1000:
		return C1
	elif y < -1000 and y > -2000:
		pieces_per_layer = 60
		return C2
	elif y < -2000 and y > -3000:
		pieces_per_layer = 85
		return C3
	elif y < -3000 and y > -4000:
		pieces_per_layer = 110
		return C4
	elif y < -4000 and y > -5000:
		pieces_per_layer = 135
		return C5
	elif y < -5000 and y > -6000:
		pieces_per_layer = 160
		return C6
	else:
		pieces_per_layer = 210
		return PALETTE[rng.randi_range(0, 5)]
