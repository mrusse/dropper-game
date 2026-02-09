extends HSlider

@export var bus_name: String = "Music"
@export var icon_path: NodePath

const MUTE_EPS: float = 0.001
const SILENCE_DB: float = -80.0

var bus_index: int = -1
var _init: bool = true
@onready var icon: TextureButton = get_node_or_null(icon_path) as TextureButton

func _ready() -> void:
	min_value = 0.0
	max_value = 1.0
	step = 0.01

	bus_index = AudioServer.get_bus_index(bus_name)

	_init = true
	value = load_saved()
	_init = false

	apply(float(value))
	icon.button_pressed = float(value) <= MUTE_EPS

	value_changed.connect(_on_value_changed)

func _on_value_changed(v: float) -> void:
	if _init:
		return

	var vol: float = clampf(v, 0.0, 1.0)
	save(vol)
	apply(vol)
	icon.button_pressed = vol <= MUTE_EPS

func apply(vol: float) -> void:
	if bus_index == -1:
		return

	if vol > MUTE_EPS:
		AudioServer.set_bus_mute(bus_index, false)
		AudioServer.set_bus_volume_db(bus_index, linear_to_db(vol))
	else:
		AudioServer.set_bus_volume_db(bus_index, SILENCE_DB)
		AudioServer.set_bus_mute(bus_index, true)

func load_saved() -> float:
	if bus_name == "Music":
		return clampf(GameState.music_volume, 0.0, 1.0)
	elif bus_name == "SFX":
		return clampf(GameState.sfx_volume, 0.0, 1.0)
	return 1.0

func save(vol: float) -> void:
	if bus_name == "Music":
		GameState.music_volume = vol
	elif bus_name == "SFX":
		GameState.sfx_volume = vol
