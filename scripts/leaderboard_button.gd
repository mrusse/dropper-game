extends Button

func _ready() -> void:
	pass

func _on_pressed() -> void:
	OS.shell_open(Config.server_base_url + "/leaderboard")
