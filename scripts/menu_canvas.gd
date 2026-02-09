extends CanvasLayer

@export var menu_camera: Camera3D
@export var player: Node3D

func _ready():
	var idx := AudioServer.get_bus_index("Music")

	if idx != -1:
		print("Music bus volume_db =", AudioServer.get_bus_volume_db(idx))
	if is_firefox():
		$FirefoxWarning.visible = true
	
	menu_camera.current = true
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)

func is_firefox() -> bool:
	if not OS.has_feature("web"):
		return false
	
	var ua = JavaScriptBridge.eval("navigator.userAgent")
	return "Firefox" in ua
