extends TextureProgressBar

var time_left := 0.0
var duration := 1.0
var active := false

func start(d: float) -> void:
	duration = d
	time_left = d
	active = true
	value = 1.0
	visible = true

func _process(delta: float) -> void:
	if not active:
		return

	time_left -= delta
	value = clampf(time_left / duration, 0.0, 1.0)

	if time_left <= 0.0:
		active = false
		visible = false
