extends TextureButton

@export var slider_path: NodePath
@export var default_restore_value: float = 0.5

const MUTE_EPS: float = 0.001

var slider: HSlider
var last_value: float = 0.5

func _ready() -> void:
	slider = get_node_or_null(slider_path) as HSlider
	last_value = float(slider.value)

func _pressed() -> void:
	if slider == null:
		return

	if slider.value > MUTE_EPS:
		last_value = float(slider.value)
		slider.value = 0.0
	else:
		if last_value <= MUTE_EPS:
			last_value = default_restore_value
		slider.value = last_value
