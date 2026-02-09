extends Node

var server_base_url: String

func _ready() -> void:
	var cfg := ConfigFile.new()
	var err := cfg.load("res://config.cfg")

	if err != OK:
		push_error("Missing config.cfg — server_base_url not set.")
		return

	server_base_url = cfg.get_value("server", "server_base_url")
	print("Fetched server_base_url: " + server_base_url + " from config.")
