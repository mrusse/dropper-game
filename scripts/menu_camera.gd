extends Camera3D

@export var center: Vector3 = Vector3(0, 0, 0)
@export var radius: float = 15.0
@export var height: float = 25.0
@export var angular_speed: float = 0.4

var angle: float = 0.0

func _ready():
	angle = 0.0
	_update_transform()

func _process(delta):
	angle -= angular_speed * delta
	_update_transform()

func _update_transform():
	var x := center.x + cos(angle) * radius
	var z := center.z + sin(angle) * radius
	var y := height

	global_position = Vector3(x, y, z)
	look_at(center, Vector3.UP)
