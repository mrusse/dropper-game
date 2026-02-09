extends Button

func _ready() -> void:
	if OS.has_feature("web"):
		$"../ExitButton".visible = false

func _on_pressed() -> void:
	get_tree().quit()
